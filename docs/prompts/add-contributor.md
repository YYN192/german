# Add a contributor (Yavor runs this)

Paste into a Claude Code session in Yavor's checkout. It asks for the
missing facts first, then makes each change after Yavor approves it.
Written for adding Viktor Devanathan on 2026-10-25; replace the name for
anyone else.

---

Add Viktor Devanathan to Stufe as a contributor: he gets write access to
the repository, his Claude Code sessions get everything they need from
the repo, and the project's docs say he is on the team. The shared Claude
setup (`CLAUDE.md`, `.claude/`, `docs/ONBOARDING.md`, `docs/prompts/`) is
already in the repo; don't rewrite it, only adjust it where Viktor's role
needs it.

First ask me, in one round of questions (use AskUserQuestion):
1. Viktor's GitHub username.
2. His role for НОИТ: co-author of the project (the regulation allows up
   to two students per project), or a helper who is not registered.
3. Whether `@claude` in issues and PRs may be triggered by him too. It
   runs on my Claude subscription (`CLAUDE_CODE_OAUTH_TOKEN`), so the
   default is no.
4. Whether he should see the GitHub Projects board "Stufe".

Then, with my answers:

**GitHub access.** Show me the command and wait for my yes before
sending: `gh api -X PUT repos/YYN192/german/collaborators/<username>`. A
personal private repo gives collaborators write access (push, branches,
issues, PRs); they cannot change settings or secrets. Confirm with
`gh api repos/YYN192/german/invitations`. If he should see the board,
tell me the steps (Projects → Stufe → ⋯ → Settings → Manage access → add
him as Writer); don't try to do it through the API.

**Protecting main.** The Free plan cannot protect a branch of a private
repository, so `.claude/hooks/guard.py` and the review rule are the
protection. Tell me in two lines that GitHub Pro (free with the GitHub
Student Developer Pack) would allow a ruleset on `main` (require a PR
and the `CI result` check, block force pushes), and that I can add it in
Settings → Rules once I have it. Don't change any repository setting.

**Docs** (one commit, `Docs: Viktor Devanathan joins as contributor`):
- `CONTRIBUTING.md`: the opening says one maintainer; make it Yavor as
  maintainer and Viktor as contributor working through PRs that Yavor
  reviews. Add the label `needs-viktor` to the flags list only if I said
  he is a co-author.
- `.github/labels.yml`: the `needs-viktor` label (same style as
  `needs-yavor`), only in that case.
- `README.md`: an authors line, matching his role.
- `docs/WORKPLAN.md` → НОИТ timeline: if he is a co-author, note that the
  idea registration (~09.12.2026) and the declarations (annexes 2–4) need
  both students' details.
- `docs/DECISIONS.md`: a dated entry: who joined, the role, what access
  he has, what stays mine (releases, signing keys, the phone, Supabase
  and Google Play admin, repository settings).
- `CLAUDE.md` already names Viktor; change it only if his role differs
  from "works on branches and pull requests".

**Claude workflows.** Only if I said yes to question 3: in
`.github/workflows/claude.yml`, allow `COLLABORATOR` as well as `OWNER`
in each `author_association` check, and add a comment that it uses my
subscription. Claude review already runs on every non-draft PR,
including his.

**My memory.** Update my auto memory with a note about the team: who
Viktor is, his role, and that he works through PRs.

**Message to Viktor.** Draft (don't send) a short message for me to send
him: accept the GitHub invitation, get his own Claude plan, follow
`docs/ONBOARDING.md`, and paste `docs/prompts/first-session.md` as his
first message. If my email tools are connected, save it as a Gmail draft
with an empty recipient; otherwise give me the text.

Run the gates if any file outside `docs/` changed. Ask before committing
and before pushing. When you finish, list what was done, what is waiting
for Viktor (accepting the invitation) and what is waiting for me (the
board, sending the message, GitHub Pro if I want branch protection).
