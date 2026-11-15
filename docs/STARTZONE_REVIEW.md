# Review startzone en worldbuilding (15-11-2026)

Rol: lead world designer en art director. Referenties RS3 en WoW alleen als richting voor opbouw en sfeer; niets overgenomen.
Gebaseerd op de code en screenshots in de repo (stand: commit van 15-11-2026). **F** = feit uit de repo, **A** = aanname, **Advies** = voorstel. [CHECK] = niet te controleren zonder meer informatie.

## 1. Samenvatting

De vallei heeft een sterk landmark (Veilspire met zwevende kroonscherf), een herkenbaar dorp en een complete kleine questlijn met dungeon en eindbaas. Maar de speler start midden in de vallei met de rug naar het dorp, met vijanden op 16 m en een eerste opdracht ("Find help in Saltwick") die de andere kant op wijst. Er is geen stapsgewijze uitleg van de besturing, en twee ingangen in dezelfde klif (Undercroft onderaan, verzegelde deur boven) maken de route onduidelijk. Saltwick leeft inmiddels (werkers, kinderen, kippen, barks), maar NPC's hebben geen dagritme en de facties en de lore komen nauwelijks in beeld. De artstijl botst nog op drie plekken: de gezichten van de basismodellen, de kale bergring en het verschil tussen gladde personages en eenvoudige gebouwen.

## 2. Scores

| Onderdeel | Score | Sterkste punt | Grootste probleem |
|---|---|---|---|
| A. Startzone | 2/5 | De Veilspire is van overal zichtbaar en is het einddoel. | Startpunt, eerste opdracht en eerste vijanden wijzen drie kanten op; geen tutorial. |
| B. Levendigheid | 3/5 | Werkende dorpelingen, kinderen, kippen, rook, meeuwen, boten, chatvenster. | Geen dagritme; 's nachts gebeurt er niets anders; geen geluid van het dorp. |
| C. Layout en schaal | 3/5 | Schaal van mensen, huizen, boten en paden klopt (gecontroleerd 14-11). | Zone is klein (dwars oversteken ~20 s rennen) en heeft maar één identiteit; bergring kaal. |
| D. Lore | 2/5 | Brenna noemt Morvaine en de Pale Archive; Warden-beeld en Veil-rune in de ruïnes. | Vijf van de zes facties zijn onzichtbaar; geen haakje naar het grotere conflict na de baas. |
| E. Art direction | 3/5 | Bouwmaterialen, harnas en natuur in één geschilderd-realistische lijn. | Gezichten van de basismodellen, wit masker van de Hollowed, grijswitte bergring. |

## 3. Bevindingen per onderdeel

### A. Startzone
- **F:** De held begint op (0, 0, 6), de camera kijkt naar het noorden (ruïnes, Veilspire). Saltwick ligt achter hem naar het zuidoosten (`main.gd`, `PLAYER_SPAWN`).
- **F:** Drie Hollowed (level 2) staan op 16 tot 30 m van de start, aggro 13 m, leash 16 m (`main.gd` `_enemy_spawns`, `hollow.gd`). De eerste quest stuurt naar Saltwick, niet naar de vijanden.
- **F:** Uitleg is één lange regel bovenin met alle toetsen (`hud.gd` `_hint`). Geen stapsgewijze tutorial.
- **F:** De klif heeft twee ingangen: de Undercroft-deur aan de voet (hoofdquest) en de Warden's Stair naar een verzegelde deur boven (optionele zaal). **A:** spelers lopen eerst de trap op, want de trap is opvallender.
- **Route nu:** start → (omdraaien) → hek en poort Saltwick → Brenna op de steigerkop → terug door de vallei naar de ruïnes (5 Veil Dust) → terug naar Brenna → klif → Undercroft → baas → baken. Verdwaalpunten: bij de start (verkeerde kant op), bij de klif (trap of deur), en het heen en weer lopen tussen ruïnes en dorp.
- **Moeilijkheid:** level 2-vijanden voor een level 1-held is pittig zonder uitleg. Undercroft 3-4 en baas 5 is een goede curve als de speler level 3 tot 4 is na de eerste quest. [CHECK] XP na Ashes on the Shore in de praktijk.
- **Lessen uit RS3/WoW (opbouw, niet kopiëren):** de speler begint naast de eerste questgever met een "!" in beeld; de eerste vijanden staan op een vaste plek op 30 tot 60 s lopen, en buiten het dorp; elke quest leert één ding; het dorp is veilig en heeft alles wat je terugbrengt (verkoper, bank, eten); de volgende zone is vanuit de eerste al zichtbaar.

### B. Levendigheid
- **F:** Dorpelingen lopen vaste routes via het padraster of staan op een werkplek met een werk-animatie; ze zeggen zinnen als je dichtbij bent; kinderen, kippen, rook, meeuwen, deinende boten, verlichte ramen en lantaarns 's avonds, vuurvliegjes 's nachts.
- **Ontbreekt:** dagritme (naar huis 's avonds, lampen aansteken, visser 's ochtends uit), interactie tussen NPC's (praten met elkaar), reacties op de speler (groeten, wijken), dorpsgeluiden (stemmen, hamer, kar), wapperende vlaggen en waslijn in de wind, vogels in de bomen, vissen die springen, een boot die uitvaart en terugkomt.
- **Geluid:** zee, wind, meeuwen en krekels hangen van de plek en het tijdstip af. [CHECK] Of de wind in de kerker uit gaat. **Advies:** een "veilig"-laag in het dorp (stemmen, zachte harp) en een "dreiging"-laag rond de ruïnes (lage toon, minder vogels).

### C. Layout en schaal
- **F:** Terrein 240 m, dorp ongeveer 30 × 60 m, klif 32 m met toren tot ~75 m. Schaal van objecten t.o.v. de held klopt.
- **Probleem:** alles ligt binnen ~100 m. Rennend (≈7 m/s) is de zone in 20 s over te steken; er is één biotoop.
- **Richtlijn POI:** in een startzone om de 20 tot 30 s lopen iets nieuws (gebouw, NPC, uitzicht, verhaalplek, vijandgroep); elke 2 tot 3 minuten een "groot" moment (dorp, dungeon, uitzicht).
- **Identiteit:** dorp (blauw/rood, hout en steen), vallei (groen, ruïnes), kerker (donker) zijn te onderscheiden. Ontbreekt: een bosrand, een boerderij of molen, een kustpad met rotsen, een kamp van de vijand.
- **Detailniveau:** bergring overdag grijswit en vlak; gras van dichtbij nog eenvoudig; het omgevallen beeld leest als steenblok.

### D. Worldbuilding en lore
- **F:** Lore staat goed in `docs/DESIGN.md` (zeven Ascendants, zes facties, de uitgewiste zevende, neutrale Warden). In het spel: Brenna (Morvaine, Pale Archive), allegiance-keuze in het karaktervenster, Warden-beeld, Veil-rune, kroonscherf.
- **Namen:** in het spel is alles Engels en consistent (Saltwick, Hollowed). Zoutwijk en Leeghuls staan alleen in oude changelog-regels; Havenhythe staat in `DESIGN.md` en `ROADMAP.md` als inspiratiebron. **Advies:** inspiratie uit andere games niet bij naam in de docs; "Zoutwijk" en "Leeghuls" niet meer gebruiken.
- **Ontbreekt:** een gezicht voor de andere facties (een reizende priester, een koopman van een andere stad, een soldaat), een reden waarom de Wardens verdwenen, en een haakje na de baas (wie doofde het licht, waar gaat de scherf heen).

### E. Art direction
- **Consequent:** terrein, bomen, bouwmaterialen, harnas en licht (ACES, geschilderde shader) zitten nu tussen gestileerd en realistisch.
- **Valt uit de toon:** gezichten van de basismodellen (plat, laag-poly), het witte gezicht van de Hollowed, de grijswitte bergring, het nog vlakke gras, sommige props zonder materiaal (pilaren uitkijkpunt verwijderd).
- **Leesbaarheid:** vijanden lezen goed door de donkere kap en het silhouet. Interactieve objecten (deuren, NPC's) hebben naamlabels; er is geen hover-outline of gloed. **Advies:** een zachte rand-gloed bij hover.

## 4. Top 10 verbeteringen (impact tegen moeite)

| # | Verbetering | Impact | Moeite | Concrete actie in Godot |
|---|---|---|---|---|
| 1 | Start bij Brenna aan de poort van Saltwick, met de Veilspire in beeld | hoog | laag | `main.gd`: `PLAYER_SPAWN` naar de dorpspoort, camera-yaw richting dorp; Brenna's "!" in beeld; vijanden pas voorbij de ruïnes. |
| 2 | Stapsgewijze tutorial in de eerste quest | hoog | midden | Nieuw `scripts/ui/tutorial.gd`: één tip tegelijk (lopen, camera, klik, skill 1, eten, backpack, questlog), getriggerd door QuestLog-stappen. Vervangt de lange hint-regel. |
| 3 | Eén duidelijke route naar de dungeon | hoog | laag | Verzegelde deur boven pas zichtbaar na de baas (tweede deel van het verhaal); questpijl/markering op de Undercroft-deur (`Interactable`). |
| 4 | Vijandkamp met opbouw | hoog | midden | `main.gd` spawns: groep van 2 losse Hollowed bij de ruïnes (lvl 1), dan een kamp van 3 (lvl 2) verder richting klif; nieuwe kleine vijand (bijv. Veil-wolf) voor variatie. |
| 5 | Dagritme voor NPC's | midden | midden | `villager.gd`: schema op `DayNight.time_of_day` (werk, plein, huis); lampenaansteker 's avonds; visser vaart 's ochtends uit. |
| 6 | Bergring en verre heuvels | midden | midden | `test_arena.gd` `_build_far_mountains`: leisteenblauwe flanken met rotsbanden, sneeuwgrens, bosrand van impostor-kaarten op de heuvels. Weinig prestatiekosten (1-2 MultiMesh). |
| 7 | Provisioner (shop) met potions en auto-use | midden | laag | Visstal-NPC krijgt een naam en winkelvenster; `Inventory.ITEMS` met Healing Potion en Fury Draught; `ActionBar` rechtsklik-menu "auto bij 50/35/20%". |
| 8 | Facties een gezicht geven | midden | midden | Drie NPC's in Saltwick: een priester van de Pale Archive, een soldaat van de bergclans, een koopman; elk één kleine quest of zin die hun gelijk laat zien. |
| 9 | Dorp groter en als echte startzone | hoog | hoog | `village.gd`: herberg, smidse met vuur, kapel of Warden-schrijn, kade van steen, tweede straat, tuinen; paden als vloeiende curven (spline) met een plein van keien. |
| 10 | Gezichten en Hollowed-masker | midden | midden | Eigen ogen en wenkbrauwen in de geschilderde shader (decal-quad op de `Head`-bone); Hollowed: donkere kap dieper en gezicht in schaduw met alleen gloeiende ogen. |

Prestaties: 1-5, 7, 8 en 10 kosten vrijwel niets. 6 kost 1-2 draw calls. 9 kost het meest (meer geometrie); houd elk gebouw één samengevoegde mesh.

## 5. Ideale eerste 15 minuten

| Min. | Locatie | Actie | Speler leert |
|---|---|---|---|
| 0-1 | Poort van Saltwick | Wakker worden; Brenna roept: "Warden!" De Veilspire staat in beeld, donker. | Bewegen (klik/WASD), camera draaien. |
| 1-2 | Steigerkop | Praten met Brenna (dialoog). Quest: "Ashes on the Shore". | Praten, questlog (L), tracker. |
| 2-3 | Dorpsstraat | Langs de provisioner: gratis vis en één potion. | Backpack (I), eten op de actiebalk. |
| 3-5 | Ruïnes (rand vallei) | Twee losse Hollowed (lvl 1). | Klikgevecht, auto retaliate, loot oppakken. |
| 5-7 | Ruïnes (midden) | Groepje van drie (lvl 2). Tip over skill 1 en Fury. | Skills, Fury, terugtrekken (leash). |
| 7-8 | Gevallen beeld en rune | Rune aanraken: korte visioen-tekst over de Wardens. | Omgevingsverhaal; eerste lore. |
| 8-9 | Terug in Saltwick | Inleveren, level-up, skillpunt. | Skilltree (K), level en XP. |
| 9-10 | Provisioner | Potion kopen, auto-use instellen. | Winkel, munten, auto-use. |
| 10-12 | Klifpad naar de Undercroft | Gemarkeerde deur; onderweg een uitzicht op de baai. | Navigeren naar een doel. |
| 12-15 | Undercroft | Eerste zaal, fakkels, eerste dungeon-vijanden. | Kerkersfeer, gevaar, voorbereid zijn. |

## 6. Open vragen

1. Mag de start naar de poort van Saltwick (punt 1), of moet de held bij de Veilspire wakker worden (verhaal)?
2. De verzegelde deur boven de klif en de Hall of the First Oath: wil je die bewaren voor na de baas, of houden als optionele zijweg nu?
3. Hoe groot mag de startzone worden? Een grotere vallei met bosrand en kustpad kost prestaties (meer bomen en gras); is 40-60 fps op High de ondergrens?
4. Welke factie krijgt als eerste een gezicht in Saltwick? (Voorstel: the Saltbound zijn er al; daarnaast de Pale Archive.)
5. Wil je een korte tutorial-pop-up (zoals WoW) of tips in de chat en boven NPC's (zoals RS3)?
