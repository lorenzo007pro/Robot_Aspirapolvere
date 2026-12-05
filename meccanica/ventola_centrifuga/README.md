# Ventola centrifuga per aspirazione (motore MT4108 370KV)

Ci sono due versioni:

- **Versione a cinghia 4:1 (consigliata)**: `ventola_cinghia.scad` e STL in `stl/cinghia/`. Fa circa 4-6 kPa. Vedi la sezione [Versione a cinghia](#versione-a-cinghia-41-alta-depressione).
- **Versione in presa diretta**: `ventola_centrifuga.scad` e STL in `stl/`. È semplice, ma arriva solo a circa 0,3-0,45 kPa. È descritta qui sotto.

Girante centrifuga semi-aperta a pale rovesce, voluta a spirale e supporto
motore, tutto stampabile in 3D e completamente parametrico (OpenSCAD).

![Assieme esploso](img/assieme_esploso.png)

| Girante | Voluta (vista dall'alto) | Supporto motore |
|---|---|---|
| ![](img/girante.png) | ![](img/voluta_corpo_alto.png) | ![](img/supporto_motore.png) |

## File

| File | Cosa è |
|---|---|
| `ventola_centrifuga.scad` | modello parametrico (tutte le misure in testa al file) |
| `stl/girante.stl` | girante Ø110, 7 pale, già orientata per la stampa |
| `stl/voluta_corpo.stl` | corpo della voluta con parete posteriore e uscita tangenziale |
| `stl/voluta_coperchio.stl` | coperchio con bocca d'aspirazione Ø50 |
| `stl/supporto_motore.stl` | tazza che tiene lo statore e si avvita dietro la voluta |

Rigenerare uno STL dopo aver cambiato un parametro:

```sh
openscad -D 'parte="girante"' -o stl/girante.stl ventola_centrifuga.scad
# parte = girante | voluta_corpo | voluta_coperchio | supporto_motore | assieme | esploso
```

## Misure da verificare sul tuo motore

Non ho trovato una scheda tecnica ufficiale "MultiMate MT4108", quindi ho usato le
quote tipiche dei motori 4108 da multirotore. **Misurale col calibro e cambia i
parametri se non corrispondono:**

| Parametro | Valore assunto | Cosa misurare |
|---|---|---|
| `motore_d` | 46,5 mm | diametro della campana rotante |
| `motore_h` | 25 mm | distanza tra la faccia di appoggio della base statore e la faccia superiore della campana |
| `albero_foro_d` | 5,2 mm | foro centrale: albero da 4 mm (o base dell'adattatore elica, se sporge) |
| `rotore_fori_pcd` | 16 mm, 4×M3 | fori filettati sulla faccia superiore della campana (interasse diagonale) |
| `base_fori_pcd` | 19 e 25 mm, M3 a croce | fori sulla base dello statore |

Il parametro più critico è `rotore_fori_pcd`: la girante si avvita direttamente
sulla campana con 4 viti M3 a testa cilindrica (lunghezza da scegliere in base
alla profondità dei fori: di solito 6-8 mm, **non devono toccare gli avvolgimenti**).

## Scelte di progetto

- **Girante Ø110 mm, pale rovesce (β = 32°), 7 pale, altezza pala 12 mm.**
  Un 370KV gira piano: a 4S (14,8 V) circa 5.400 giri/min a vuoto e
  4.000-4.800 sotto carico. Per compensare servono diametro grande e pale
  rovesce, che hanno buon rendimento e assorbimento di potenza stabile (il
  motore non si sovraccarica se la bocca viene ostruita).
- **Semi-aperta** (senza disco anteriore): stampabile senza supporti. La tenuta è
  data dal coperchio piatto a 1 mm dalle pale (`gioco_assiale`).
- **Voluta a spirale** che cresce di 28 mm in un giro, uscita tangenziale
  28 × 16,5 mm.
- **Senso di rotazione: antiorario guardando dalla bocca d'aspirazione.** Se il
  motore gira al contrario, inverti due dei tre fili verso l'ESC.

## Prestazioni attese (stima)

Con Ø110 mm a ~4.500 giri/min la velocità periferica è ~26 m/s, quindi la
depressione utile sarà dell'ordine di **300-450 Pa** (30-45 mm di colonna
d'acqua) con portata buona. È sufficiente per polvere fine e piccoli detriti
su pavimento duro, ma inferiore ai robot commerciali (1.500-3.000 Pa).

Per aumentare l'aspirazione, in ordine di convenienza:
1. Alzare la tensione: molti 4108 370KV accettano 3-6S. A 6S i giri salgono di
   circa 1,5 volte e la depressione di circa 2,2 volte (verifica motore ed ESC).
2. Aumentare `D2` (es. 130 mm): la depressione cresce col quadrato del diametro.
3. Tenere stretto il bocchettone e sigillare bene il percorso dell'aria.

## Stampa e montaggio

- Materiale: PETG consigliato (PLA va bene per le prove). Girante con 3-4
  perimetri e riempimento 40%+, strati 0,2 mm.
- Tutti i pezzi sono già orientati senza sbalzi: girante con il disco sul
  piatto, corpo con la parete posteriore sul piatto, coperchio piatto,
  supporto con il fondo sul piatto.
- **Equilibratura**: prima di montare la voluta, fai girare la girante a basso
  regime. Se vibra, aggiungi nastro o colla a caldo sul lato leggero del disco.
- Montaggio:
  1. Viti M3 svasate (3×) dall'interno della voluta attraverso la parete
     posteriore e la flangia del supporto, con dado dietro.
  2. Motore dentro il supporto, fissato dal fondo con viti M3 nella base statore.
  3. Girante sulla campana con 4 viti M3 (attraverso le lamature sul mozzo).
  4. Coperchio con 5 viti M3 autofilettanti nelle torrette.

---

## Versione a cinghia 4:1 (alta depressione)

![Assieme esploso a cinghia](img/cinghia/assieme_esploso.png)

| Girante Ø95 | Telaio cuscinetti + motore | Puleggia motore 80T |
|---|---|---|
| ![](img/cinghia/girante.png) | ![](img/cinghia/telaio.png) | ![](img/cinghia/puleggia_motore.png) |

### Perché la cinghia

La depressione cresce col quadrato della velocità periferica della girante. In
presa diretta il 370KV dà circa 26 m/s al bordo. Con la cinghia 4:1 la girante
Ø95 gira a circa 16.000-18.000 giri/min e il bordo arriva a 80-90 m/s:

| | Presa diretta | Cinghia 4:1 |
|---|---|---|
| Giri girante (4S, sotto carico) | ~4.500 | ~16.000-18.000 |
| Velocità al bordo | ~26 m/s | ~80-90 m/s |
| Depressione stimata | 0,3-0,45 kPa | **4-6 kPa** |
| Potenza assorbita | < 50 W | 150-250 W (6-16 A a 4S) |

Per confronto, i robot commerciali dichiarano 2-8 kPa (valore massimo a bocca
chiusa) e un aspiratore industriale 20-25 kPa con 1.000-1.400 W. Il livello
industriale non è raggiungibile con questo motore e una girante stampata: il
motore regge circa 300 W e la plastica a ~180 m/s si romperebbe.

### Componenti da comprare (circa 8-10 €)

- 2 cuscinetti **608** (8×22×7, quelli dei pattini)
- **barra filettata M8** lunga circa 100 mm, oppure una vite M8×100, con 6 dadi M8 e 4 rondelle
- **puleggia GT2 20 denti, foro 8 mm**, in metallo con grani
- **cinghia GT2 chiusa da 200 mm**, larga 6 mm
- viti M3: 4 per la puleggia sulla campana, 4 per il motore sul telaio, 3 svasate per il telaio sulla voluta, 5 autofilettanti per il coperchio

### Parti stampate (`stl/cinghia/`)

| File | Note di stampa |
|---|---|
| `girante.stl` | PETG o ASA, **riempimento 100%**, 4 perimetri |
| `voluta_corpo.stl`, `voluta_coperchio.stl` | PETG, 3 perimetri, riempimento 30% |
| `telaio.stl` | PETG, riempimento 50%; i cuscinetti entrano a pressione |
| `puleggia_motore.stl` | PETG, strati 0,12-0,16 mm per i denti |

### Montaggio

1. Pianta a pressione i due 608 nel telaio. Infila la barra M8 e bloccala con
   dado e rondella sopra e sotto la coppia di cuscinetti: le rondelle devono
   toccare solo l'anello interno.
2. Fissa il telaio alla voluta con 3 viti M3 svasate dall'interno.
3. Monta la girante sull'albero, chiusa tra due dadi M8 con rondella, a 0,8 mm
   dalla parete. Usa frenafiletti o un controdado.
4. Avvita la puleggia 80T sulla campana del motore e il motore sotto la piastra
   del telaio con le asole. Monta la puleggia 20T sull'albero, alla stessa
   altezza della 80T.
5. Monta la cinghia e tendila facendo scorrere il motore nelle asole (±3 mm).
6. Chiudi il coperchio.

### Sicurezza e messa in servizio

- **Equilibra la girante** prima di salire di giri: a 18.000 giri/min anche
  0,1 g di squilibrio fa vibrare tutto. Mettila sull'albero appoggiato a due
  lame o cuscinetti, guarda dove si ferma il lato pesante e togli materiale
  da lì (oppure aggiungi materiale sul lato opposto).
- Fai le prime prove **con la voluta chiusa** e sali di gas gradualmente
  (25%, 50%, 75%) controllando vibrazioni e temperatura dei cuscinetti.
- Imposta sull'ESC un limite di corrente o di gas massimo, e non far
  lavorare a lungo il motore a bocca completamente chiusa.
- Con l'MT4108 non superare 4S. Se un giorno cambi ESC, ricalcola: a 6S i giri
  della girante salirebbero a ~27.000, oltre il limite sicuro per una
  girante stampata.

### Parametri da verificare

Sono gli stessi della versione diretta (fori campana, altezza motore, fori
base), più:

- `base_fori_pcd = [25, 19]`: la coppia a 25 mm è orientata lungo la cinghia.
  Se il tuo motore ha un mozzo centrale sotto la base più grande di 8 mm,
  aumenta `base_foro_centro_d`.
- Se trovi una cinghia di altra lunghezza, cambia `cinghia_L`: l'interasse si
  ricalcola da solo (200 mm → 46 mm).
