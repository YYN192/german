"""Create the "Stufe" project board described in CONTRIBUTING.md.

Needs the project scope once:  gh auth refresh -s project
Run from the repo root:         python3 tool/github/create_board.py

Creates the user project, links it to the repository, sets the Status
options, adds Priority / Size / Area single-select fields and a two-week
Iteration field, adds every open issue and fills Priority, Size and Area
from the issue labels. Safe to re-run: existing project, fields and items
are reused. Views and built-in workflows have no API: see the printout.
"""
import json
import subprocess
from datetime import date, timedelta

OWNER, REPO, TITLE = "YYN192", "german", "Stufe"
STATUS = ["Backlog", "Ready", "In progress", "In review", "Done"]
SELECTS = {
    "Priority": ["P0", "P1", "P2", "P3"],
    "Size": ["S", "M", "L"],
    "Area": ["content", "practice", "srs", "speech", "ui", "db", "build", "ci", "docs"],
}
COLORS = {"Backlog": "GRAY", "Ready": "BLUE", "In progress": "YELLOW", "In review": "PURPLE", "Done": "GREEN"}


def gql(query: str, **variables) -> dict:
    args = ["gh", "api", "graphql", "-f", f"query={query}"]
    for k, v in variables.items():
        args += ["-F" if isinstance(v, (int, bool)) else "-f", f"{k}={v}"]
    out = subprocess.run(args, capture_output=True, text=True)
    if out.returncode:
        raise SystemExit(out.stderr or out.stdout)
    return json.loads(out.stdout)["data"]


def gql_json(query: str, variables: dict) -> dict:
    payload = json.dumps({"query": query, "variables": variables})
    out = subprocess.run(["gh", "api", "graphql", "--input", "-"], input=payload, capture_output=True, text=True)
    if out.returncode:
        raise SystemExit(out.stderr or out.stdout)
    return json.loads(out.stdout)["data"]


def main() -> None:
    owner_id = gql("query($l:String!){user(login:$l){id}}", l=OWNER)["user"]["id"]
    repo_id = gql("query($o:String!,$n:String!){repository(owner:$o,name:$n){id}}", o=OWNER, n=REPO)["repository"]["id"]
    projects = gql("query($l:String!){user(login:$l){projectsV2(first:50){nodes{id title number}}}}", l=OWNER)
    project = next((p for p in projects["user"]["projectsV2"]["nodes"] if p["title"] == TITLE), None)
    if not project:
        project = gql("mutation($o:ID!,$t:String!){createProjectV2(input:{ownerId:$o,title:$t}){projectV2{id title number}}}",
                      o=owner_id, t=TITLE)["createProjectV2"]["projectV2"]
        gql("mutation($p:ID!,$r:ID!){linkProjectV2ToRepository(input:{projectId:$p,repositoryId:$r}){repository{id}}}",
            p=project["id"], r=repo_id)
    pid = project["id"]
    gql_json("mutation($p:ID!,$d:String!,$r:String!){updateProjectV2(input:{projectId:$p,shortDescription:$d,readme:$r,public:false}){projectV2{id}}}",
             {"p": pid, "d": "Stufe: issues and PRs by status, priority, size and area",
              "r": "How to use this board: see CONTRIBUTING.md → Issues → Board in the repository."})

    def fields() -> dict:
        q = """query($p:ID!){node(id:$p){... on ProjectV2{fields(first:50){nodes{
          ... on ProjectV2FieldCommon{id name dataType}
          ... on ProjectV2SingleSelectField{options{id name}}}}}}}"""
        return {f["name"]: f for f in gql(q, p=pid)["node"]["fields"]["nodes"]}

    f = fields()
    # Status: replace the default Todo/In Progress/Done options.
    status_opts = [{"name": n, "color": COLORS[n], "description": ""} for n in STATUS]
    if [o["name"] for o in f["Status"].get("options", [])] != STATUS:
        gql_json("mutation($f:ID!,$o:[ProjectV2SingleSelectFieldOptionInput!]){updateProjectV2Field(input:{fieldId:$f,singleSelectOptions:$o}){projectV2Field{... on ProjectV2SingleSelectField{id}}}}",
                 {"f": f["Status"]["id"], "o": status_opts})
    for name, opts in SELECTS.items():
        if name not in f:
            gql_json("mutation($p:ID!,$n:String!,$o:[ProjectV2SingleSelectFieldOptionInput!]){createProjectV2Field(input:{projectId:$p,dataType:SINGLE_SELECT,name:$n,singleSelectOptions:$o}){projectV2Field{... on ProjectV2SingleSelectField{id}}}}",
                     {"p": pid, "n": name, "o": [{"name": o, "color": "GRAY", "description": ""} for o in opts]})
    if "Iteration" not in f:
        start = date.today() - timedelta(days=date.today().weekday())
        gql_json("mutation($p:ID!,$c:ProjectV2IterationFieldConfigurationInput!){createProjectV2Field(input:{projectId:$p,dataType:ITERATION,name:\"Iteration\",iterationConfiguration:$c}){projectV2Field{... on ProjectV2IterationField{id}}}}",
                 {"p": pid, "c": {"startDate": start.isoformat(), "duration": 14, "iterations": []}})
    f = fields()
    opt = {name: {o["name"]: o["id"] for o in f[name]["options"]} for name in ["Status", *SELECTS]}

    issues = json.loads(subprocess.run(["gh", "issue", "list", "--repo", f"{OWNER}/{REPO}", "--state", "open",
                                        "--limit", "500", "--json", "id,number,labels"], capture_output=True, text=True, check=True).stdout)
    for issue in issues:
        item = gql("mutation($p:ID!,$c:ID!){addProjectV2ItemById(input:{projectId:$p,contentId:$c}){item{id}}}",
                   p=pid, c=issue["id"])["addProjectV2ItemById"]["item"]["id"]
        labels = [l["name"] for l in issue["labels"]]
        values = {"Status": "Backlog"}
        for l in labels:
            if l.startswith("priority:"):
                values["Priority"] = l.split(":")[1].upper()
            elif l.startswith("size:"):
                values["Size"] = l.split(":")[1].upper()
            elif l.startswith("area:") and "Area" not in values:
                values["Area"] = l.split(":")[1]
        for field, value in values.items():
            gql("mutation($p:ID!,$i:ID!,$f:ID!,$o:String!){updateProjectV2ItemFieldValue(input:{projectId:$p,itemId:$i,fieldId:$f,value:{singleSelectOptionId:$o}}){projectV2Item{id}}}",
                p=pid, i=item, f=f[field]["id"], o=opt[field][value])
        print(f"#{issue['number']}: {values}")

    number = gql("query($p:ID!){node(id:$p){... on ProjectV2{number url}}}", p=pid)["node"]
    print(f"\nBoard: {number['url']}")
    print("""Finish in the browser (no API for these):
  Views: rename "View 1" to Board (layout Board, group by Status);
         + Roadmap (layout Roadmap, group by milestone);
         + Needs Yavor (layout Table, filter label:needs-yavor is:open).
  Workflows (… → Workflows): enable "Auto-add to project" (repo german, filter is:issue,pr is:open),
         "Item closed" → Done, "Pull request merged" → Done, "Auto-archive items" (closed for 14 days).""")


if __name__ == "__main__":
    main()
