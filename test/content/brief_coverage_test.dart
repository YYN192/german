import 'package:flutter_test/flutter_test.dart';
import 'package:stufe/features/content/domain/entities/content_item.dart';
import 'package:stufe/features/content/domain/entities/curriculum.dart';

import '../helpers/content_fixture.dart';

/// M1 acceptance: every list in BRIEF §9 exists in the content. The lists
/// below are copied from the brief so a dropped item fails loudly.
List<String> _w(String s) => s.trim().split(RegExp(r'\s*,\s*'));

// §9.2 + §9.3 + §9.5 course nouns ("article Lemma").
final _nouns = _w('''
die Ameise, das Bild, der Computer, das Dach, der Elefant, der Fisch, die Gans,
die Hexe, der Igel, die Jacke, das Kind, die Lampe, der Mond, das Nest, das Obst,
das Pferd, das Quadrat, der Rucksack, der Skorpion, der Tiger, die Uhr, der Vogel,
der Wurm, das Xylophon, der Yeti, die Ziege, der Zoo, der Ärger, das Öl, die Übung,
der König, die Königin,
der Name, das Ehepaar, die Zahl, das Buch, das Hobby, das Verb, die Stunde, das Land,
die Stadt, der Tee, das Heft, der Tag, das Haus, das Kino, der Kuchen, der Montag,
das Boot, die Pause, die Puppe, das Alphabet, die Quelle, der Rhythmus, der Herr,
die Adresse, der Typ, die Suppe, das Theater, die Information, der Juli, der Vokal,
die Vase, der Vater, das Wasser, der Text, der Käse, der Satz, der Mai, das Ei,
die Seite, die Butter, die Mutter, die Leute, die Möhre, die Tür, die Wespe, die Post,
der Mann, die Frau, der Baum, der Lehrer, die Eltern, die Ferien, der Buchstabe,
der Junge, der Bruder, der Nachbar, der Schüler, der Löwe, der Hahn, der Kater,
der Arzt, der Politiker, der Verkäufer, der Techniker, der Bau, der Kopf, der Pfirsich,
der Zwilling, der Demonstrant, der Student, der Kandidat, der Optimist, der Friseur,
der Biologe, der Pianist, der Ingenieur, der Wind, der Passat, die Brise, der Regen,
der Schnee, der Hagel, der Musala, der Mont Blanc, der Opel, der Fiat, der Mercedes,
der BMW, der Wein, der Schnaps, der Whisky, der Wodka, das Bier, der Diamant, der Topas,
die Schwester, die Freundin, die Nachbarin, die Schülerin, die Ärztin, die Verkäuferin,
die Lehrerin, die Politikerin, die Technikerin, die Kuh, die Löwin, die Ente, die Henne,
die Katze, die Eiche, die Tanne, die Weide, die Tulpe, die Nelke, die Rose, die Kirsche,
die Aprikose, die Erdbeere, die Banane, die Birne, die Pflaume, die Traube, der Apfel,
die Eins, die Zwei, die Drei, die Vier, die Fünf, die Sechs, die Sieben, die Acht,
die Neun, die Zehn, die Elf, die Zwölf,
die Reise, die Treppe, die Stufe, die Kette, die Silbe, die Freiheit, die Gesundheit,
die Dankbarkeit, die Ewigkeit, die Freundschaft, die Wissenschaft, die Bücherei,
die Bäckerei,
der Dienstag, der Mittwoch, der Donnerstag, der Freitag, der Samstag, der Sonntag,
die Woche, der Januar, der Februar, der März, der April, der Juni, der August,
der September, der Oktober, der November, der Dezember, der Frühling, der Sommer,
der Herbst, der Winter, der Morgen, der Vormittag, der Mittag, der Nachmittag,
der Abend, die Nacht,
der Norden, der Nordosten, der Osten, der Südosten, der Süden, der Südwesten,
der Westen, der Nordwesten,
das Deutschland, das Österreich, das Bulgarien, das Afrika, das Amerika,
das Australien, das Europa, das Berlin, das Sofia, die Antarktis, die Schweiz,
die Türkei, die USA, die Niederlande, der Iran, der Irak,
das Baby, das Fohlen, das Küken, das Ferkel, das Eisen, das Blei, das Natrium,
das Lesen, das Spielen, das Lernen, das Essen, das Gute, das Schöne, das Kaninchen,
das Kätzchen, das Büchlein, das Ereignis, das Schicksal, das Eigentum, der Reichtum,
das Duett, das Parlament, das Museum, das Praktikum, das Stipendium, das Studium,
das Klima, das Auto, das Tempo, das Konto, der Hengst, die Stute, das Huhn,
das Schwein, der Eber, die Sau
''');

// §9.5.9 transfer nouns (+ das Reisen for E23).
final _transfer = _w('''
die Zeitung, die Wohnung, die Meinung, die Schönheit, die Krankheit, die Möglichkeit,
die Mannschaft, die Landschaft, die Polizei, die Energie, die Biologie, die Studentin,
die Pianistin, die Kandidatin, die Schule, die Straße, die Blume, die Tasche, das Auge,
das Ende, die Birke, die Zitrone, die Orange, die Lilie, der Ahorn, der Honig, der Essig,
der Teppich, der Schmetterling, der Lehrling, der Praktikant, der Präsident, der Patient,
der Soldat, der Tourist, der Journalist, der Psychologe, das Resultat, der Onkel,
der Sohn, der Opa, das Mädchen, der Sturm, der Taifun, der Monsun, der Nieselregen,
der Rum, der Sekt, der Likör, der Quarz, der Rubin, der Audi, der Porsche, der Everest,
der Olymp, die Zugspitze, das Kalb, das Lamm, das Gold, das Silber, das Kupfer,
das Aluminium, das Frankreich, das Italien, das Asien, das Wien, das Paris,
die Slowakei, die Ukraine, das Schwimmen, das Tanzen, das Kochen, das Singen, das Neue,
das Brötchen, das Häuschen, das Fräulein, das Ergebnis, das Zeugnis, das Wachstum,
das Instrument, das Dokument, das Zentrum, das Datum, das Thema, das Drama, das Radio,
das Büro, das Ballett, das A, das Ü, das Reisen
''');

final _verbs = _w('''
heißen, machen, kochen, lesen, essen, fahren, treffen, sagen, haben, wohnen, sehen,
backen, leben, kennen, kommen, zahlen, zählen, erzählen, hören, möchten, müssen,
sprechen, stehen, spielen, singen, zeichnen, schwimmen, lernen, tanzen, reisen,
bilden, bummeln, sammeln, klingeln, lächeln, schlafen, waschen, gefallen, braten,
laufen, helfen, nehmen, geben, vergessen, sein, wissen
''');

final _transferVerbs = _w('''
arbeiten, finden, öffnen, rechnen, sitzen, küssen, tragen, werfen, sterben,
empfehlen, stehlen
''');

final _words = _w('''
danke, alle, alles, ich, mich, du, sechs, sehr, gut, ihn, sieben, in, bitte, billig,
ja, nein, oder, bequem, richtig, zusammen, heiß, vier, zwei, heute, kühl, schön,
schon, eben, lecker, nett, kurz, kaputt, einfach, eins, drei, fünf, acht, neun, zehn,
elf, zwölf
''');

final _phrases = [
  'Hallo, Max!',
  'Hallo, Jörg!',
  'Guten Morgen!',
  'Guten Tag, Frau Weber!',
  'Guten Tag, Herr Sauer!',
  'Guten Tag, Herr Weber!',
  'Tschüs!',
  'Auf Wiedersehen!',
  'Wie heißt du?',
  'Wie heißen Sie?',
  'Woher kommst du?',
  'Woher kommen Sie?',
  'Wie geht es dir?',
  'Wie geht es Ihnen?',
  'Sehr gut, danke!',
  'Gut, danke!',
  'Auch gut!',
  'Es geht.',
  'Nicht so gut.',
];

final _chunks = [
  'Ich komme aus Deutschland.',
  'Ich komme aus Bulgarien.',
  'Ich komme aus Österreich.',
  'Ich komme aus der Schweiz.',
  'Ich komme aus der Türkei.',
  'Ich komme aus den USA.',
  'Ich komme aus den Niederlanden.',
  'Ich komme aus dem Iran.',
  'Ich komme aus dem Irak.',
  'Ich komme aus Sofia.',
];

void main() {
  late Curriculum c;

  setUpAll(() async {
    c = await loadRealCurriculum();
  });

  test('Given §9, then the counts match the brief exactly', () {
    expect(c.itemsOfType<Letter>().length, 30);
    expect(c.itemsOfType<SoundRule>().length, 60);
    expect(c.itemsOfType<MinimalPair>().length, 23);
    expect(c.itemsOfType<GenderRule>().length, 24);
    expect(c.sentences.where((s) => !s.clozeOnly).length, 52);
    // The brief's bank; grammar entries (the accusative) came later.
    expect(c.errors.where((e) => e.grammar == null).length, 28);
    expect(c.pronounSwaps.length, greaterThanOrEqualTo(24));
    expect(c.itemsOfType<PronounItem>().length, 9);
    expect(c.itemsOfType<SequenceSet>().length, 6);
    expect(c.animalFamilies.length, 3);
    expect(c.spellingWords.length, 20);
  });

  test('Given §9 nouns, then every one exists with the right article', () {
    final course = {
      for (final n in c.itemsOfType<Noun>().where((n) => !n.isTransferOnly))
        n.withArticle,
    };
    for (final n in _nouns) {
      expect(course, contains(n));
    }
    expect(course.length, _nouns.length, reason: 'no extra course nouns');
  });

  test('Given §9.5.9, then every transfer noun exists', () {
    final transfer = {
      for (final n in c.itemsOfType<Noun>().where((n) => n.isTransferOnly))
        n.withArticle,
    };
    for (final n in _transfer) {
      expect(transfer, contains(n));
    }
    expect(transfer.length, _transfer.length);
  });

  test('Given §9 verbs, then every lesson and transfer verb exists', () {
    final lesson = {
      for (final v in c.itemsOfType<Verb>().where((v) => !v.isTransferOnly))
        v.infinitive,
    };
    final transfer = {
      for (final v in c.itemsOfType<Verb>().where((v) => v.isTransferOnly))
        v.infinitive,
    };
    expect(lesson, _verbs.toSet());
    expect(transfer, _transferVerbs.toSet());
  });

  test('Given §9 words, phrases and chunks, then every one exists', () {
    expect(c.itemsOfType<Word>().map((w) => w.german).toSet(), _words.toSet());
    expect(
      c.itemsOfType<Phrase>().map((p) => p.german).toSet(),
      _phrases.toSet(),
    );
    expect(
      c.itemsOfType<Chunk>().map((p) => p.german).toSet(),
      _chunks.toSet(),
    );
  });
}
