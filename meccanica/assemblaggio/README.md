# Assemblaggio completo (bozza degli ingombri)

Bozza parametrica di tutto il robot, fatta per capire dove sta ogni cosa.
Le parti che conosciamo sono modellate con le loro misure: motori TT, RS-445PA e
la ventola a cinghia di `../ventola_centrifuga/` (richiamata direttamente, quindi se
cambi la ventola cambia anche qui). L'elettronica che non abbiamo ancora
inventariato è fatta con **scatole segnaposto** colorate.

> **Non è ancora un progetto da stampare.** Serve per decidere gli spazi; le parti
> vere (telaio, carrozzeria a pannelli, supporti) verranno disegnate dopo.

![Assieme con carrozzeria trasparente](img/iso.png)

| Carrozzeria | Interni | Interni dal retro |
|---|---|---|
| ![](img/iso_carrozzeria.png) | ![](img/iso_interni.png) | ![](img/iso_interni_retro.png) |

## Vincolo dei 30 cm

Ho letto il vincolo così: **la larghezza totale deve stare sotto i 30 cm con
margine**, quindi l'ho fissata a **260 mm** (2 cm di margine per lato). La
lunghezza non ha vincoli, quindi il robot è più lungo che largo, come una
macchina.

![Vista frontale nel varco da 300 mm](img/vista_fronte_varco.png)

Conseguenza da sapere: in un corridoio da 30 cm **il robot passa dritto ma non
riesce a girarsi su sé stesso**. Ruotando sul posto spazza un cerchio di circa
45 cm. In fondo a un passaggio stretto deve tornare indietro in retromarcia (il
firmware dovrà gestirlo; il paraurti anteriore non protegge in retro, quindi
in futuro conviene un sensore posteriore).

## Misure principali

| | Valore |
|---|---|
| Larghezza massima | **260 mm** (ruote comprese, a filo carrozzeria) |
| Lunghezza (paraurti compreso) | **338 mm** |
| Altezza massima | **136 mm** sulla gobba della ventola, **50 mm** al muso |
| Luce da terra | 10 mm sotto il telaio base |
| Passo (asse anteriore-posteriore) | 150 mm |
| Ruote | Ø65 × 26 mm (quelle dei motori TT) |
| Spazzola centrale | Ø45 × 160 mm |
| Cassetto polvere | 82 × 152 × 54 mm esterni, **circa 400 ml utili** |

![Vista dall'alto](img/vista_alto.png)

![Vista laterale](img/vista_lato.png)

## Disposizione, da davanti a dietro

1. **Paraurti a tutta larghezza** (grigio scuro) su 3 microswitch, con angoli
   smussati e corsa di qualche mm prima della carrozzeria.
2. **Spazzola centrale** subito dietro il paraurti, davanti alle ruote: è la
   "presa d'aria" del muso a cuneo. Il motore **RS-445PA** è sdraiato sul lato
   destro, parallelo al senso di marcia, e muove la spazzola con una **vite
   senza fine** (riduzione 10-15:1). L'RS-445 gira veloce, la spazzola deve
   girare a circa 1.000-1.500 giri/min, quindi la riduzione serve comunque e la
   vite senza fine fa anche l'angolo di 90°.
3. **Ruote anteriori** (asse a x = +40). I motori TT stanno all'interno delle
   ruote, rivolti verso il centro del robot.
4. **Baia centrale con il cassetto polvere** (azzurro), tra i due motori
   anteriori. L'ingresso è in basso davanti (dalla spazzola), poi c'è il
   **filtro verticale** e l'uscita in alto dietro, verso il condotto della
   ventola. Il cassetto si estrae **dall'alto** aprendo lo sportello nero sul
   tetto. Lo **sportello sul fondo** (blu) si apre per svuotarlo. La baia è
   passante, quindi si può sostituire con il **modulo mop** (vedi sotto).
5. **Batteria 4S** in basso al centro, subito dietro la baia: è il punto più
   basso e più centrale rimasto libero, e il baricentro cade tra i due assi.
6. **Arduino** sopra la batteria, sotto il condotto.
7. **Ventola a cinghia** dietro, al centro. Il motore MT4108 è in basso
   (campana a 14 mm da terra), la voluta in alto e la bocca rivolta verso
   l'alto. Il condotto parte dal cassetto e scende nella bocca. L'aria esce
   verso il retro sul lato sinistro, dalle feritoie in coda.
8. **Ruote posteriori** (asse a x = -110). Sopra le ruote posteriori ci sono
   le tasche per l'elettronica di potenza: **driver motori** e **MOSFET
   spazzola** a sinistra, **ESC** e **convertitore buck** a destra. Così stanno
   vicino ai motori e lontano dall'Arduino.
9. **Coda arrotondata**, per ruotare senza agganciare gli spigoli.
   Interruttore e presa di ricarica sono sul retro.

Ci sono 6 **sensori di caduta IR** sotto il telaio: 2 davanti alla spazzola,
2 agli angoli anteriori e 2 in coda.

## Trazione 4x4 intercambiabile

Ogni ruota è un **modulo di trazione** separato (ruota + motore TT + supporto
verde). Il supporto si avvita al telaio base, quindi in futuro si può sostituire
con un modulo cingolo senza toccare il resto. Tutte le misure sono in testa al
file (`x_asse_ant`, `x_asse_post`, `y_ruota`, `ruota_d`...).

## Modulo mop (futuro)

Con `modulo_baia="mop"` al posto del cassetto compare il modulo di lavaggio:
serbatoio, pompa e panno in microfibra che appoggia a terra attraverso la baia.

![Modulo mop](img/iso_modulo_mop.png)

## Cosa occupa più spazio

**L'altezza di 136 mm dipende quasi tutta dalla ventola a cinghia.** Il suo
gruppo è alto 104 mm, perché il motore pende sotto la voluta e sotto c'è anche
il cuscinetto. A questo si aggiungono 14 mm da terra e il condotto sopra la bocca.
Senza la ventola il resto del robot starebbe sotto i 95 mm.

Se ti serve che passi sotto divani o mobili, il prossimo passo è ridisegnare il
supporto della ventola con il **motore affiancato alla voluta**, montato dritto
sulla stessa piastra e con la cinghia sotto. Così il gruppo scenderebbe a circa
60 mm e il robot a circa 95-100 mm di altezza. Prestazioni e componenti
restano uguali.

## Segnaposto da confermare

| Segnaposto | Misura usata | Note |
|---|---|---|
| Batteria | 105 × 34 × 30 | LiPo 4S 2200 mAh tipica |
| Arduino | 101,6 × 53,3 × 15 | ingombro di un Mega (un Uno o un Nano ci stanno comodi) |
| Driver motori | 43 × 43 × 27 | L298N; un TB6612 è molto più piccolo |
| ESC | 55 × 26 × 12 | |
| Buck | 43 × 21 × 14 | tipo LM2596: **i TT sono motori da 3-6 V**, con la 4S servono un buck oppure un PWM limitato |
| MOSFET spazzola | 33 × 24 × 12 | modulo tipo IRF520/D4184 |

Quando mi mostri l'elettronica che hai, sostituisco le scatole con le misure
vere.

## File

| File | Cosa è |
|---|---|
| `robot_assieme.scad` | assieme parametrico; tutte le misure sono in testa al file |
| `render.sh` | rigenera tutte le immagini in `img/` |
| `stl/assieme_completo.stl` | tutto il robot in un pezzo, solo da guardare in un visualizzatore 3D |
| `stl/carrozzeria.stl`, `paraurti.stl`, `telaio_base.stl`, `cassetto.stl` | singole parti in bozza (non ancora divise per la stampa) |

Viste e parti si scelgono con `vista`:

```sh
openscad -D 'vista="assieme"' robot_assieme.scad
# vista = assieme | interni | pianta | fianco | varco
#       | carrozzeria | paraurti | telaio_base | cassetto
openscad -D 'vista="interni"' -D 'modulo_baia="mop"' robot_assieme.scad
openscad -D 'vista="carrozzeria"' -o stl/carrozzeria.stl robot_assieme.scad
```

La forma della carrozzeria è definita dalla tabella `stazioni`: per ogni
sezione ci sono la posizione x, la mezza larghezza e l'altezza del tetto. Gli
smussi laterali (`smusso_w`, `smusso_h`) e il fianco che rientra in basso
(`rientro_basso`) danno l'aspetto sfaccettato. Dopo ogni modifica la console di OpenSCAD
stampa lunghezza, larghezza, altezza e margine nel varco (riga `INGOMBRO`).
