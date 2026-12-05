# Ventola centrifuga per aspirazione (motore MT4108 370KV)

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
