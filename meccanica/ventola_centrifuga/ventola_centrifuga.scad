// =====================================================================
//  Ventola centrifuga per robot aspirapolvere
//  Motore: MultiMate MT4108 370KV (outrunner, 3-4S, ESC)
//  Girante semi-aperta a pale rovesce (backward-curved) + voluta a spirale
//  + supporto motore. Tutto parametrico: modifica i valori qui sotto.
//
//  Uso:
//    openscad -D 'parte="girante"' -o girante.stl ventola_centrifuga.scad
//    parte = "girante" | "voluta_corpo" | "voluta_coperchio"
//          | "supporto_motore" | "assieme" | "esploso"
//
//  Sistema di riferimento: z=0 e' la faccia INTERNA della parete
//  posteriore della voluta (lato motore). L'aria entra da +z (coperchio),
//  la girante ruota in senso ANTIORARIO guardando dal lato aspirazione.
//  Unita': mm
// =====================================================================

parte = "assieme";

/* [Motore - DA MISURARE E CONFERMARE] */
motore_d          = 46.5;  // diametro campana rotore
motore_h          = 25;    // dalla flangia di base dello statore alla faccia superiore del rotore
albero_foro_d     = 5.2;   // foro centrale girante (albero 4 mm o base adattatore elica)
rotore_fori_pcd   = 16;    // interasse (diametro) dei 4 fori M3 sulla campana
rotore_fori_n     = 4;
rotore_fori_d     = 3.3;   // passaggio vite M3
base_fori_pcd     = [19, 25]; // fori M3 base statore (schema a croce 19/25 tipico 41xx)
base_foro_centro_d = 12;   // foro centrale nella base (circlip/albero sotto)

/* [Girante] */
D2          = 110;   // diametro esterno girante
D_occhio    = 50;    // diametro occhio di aspirazione (foro nel coperchio)
r_pala_in   = 21;    // raggio di attacco pale (bordo d'ingresso)
n_pale      = 7;
beta_deg    = 32;    // angolo pala rispetto alla tangente (pale rovesce)
pala_s      = 1.8;   // spessore pala
pala_h      = 12;    // altezza pala (costante, girante semi-aperta)
disco_s     = 2.5;   // spessore disco posteriore
mozzo_d     = 26;    // diametro mozzo rinforzato
mozzo_h     = 3;     // rialzo mozzo sul disco
svasatura_d = 6.2;   // lamatura teste viti M3 sul mozzo

/* [Voluta] */
gioco_assiale = 1.0; // gioco pale-coperchio e disco-parete
gioco_lingua  = 4;   // distanza lingua (cutwater) - bordo girante
crescita      = 28;  // aumento del raggio della spirale in 360 gradi
lung_uscita   = 35;  // lunghezza condotto d'uscita tangenziale
parete        = 2.4; // spessore pareti
fondo_s       = 3;   // spessore parete posteriore
coperchio_s   = 3;   // spessore coperchio
foro_rotore_d = 52;  // foro nella parete posteriore per la campana
collare_h     = 10;  // altezza collare d'ingresso sul coperchio
boss_d        = 8;   // torrette viti M3 di chiusura
boss_foro_corpo = 2.7; // M3 autofilettante nel corpo
boss_foro_cop   = 3.4; // passaggio M3 nel coperchio

/* [Supporto motore] */
supp_parete   = 3;
supp_fondo_s  = 4;
supp_fori_pcd = 66;  // viti M3 svasate dalla parete interna della voluta
supp_fori_n   = 3;

$fn = 96;

// ------------------------- grandezze derivate -------------------------
r2      = D2/2;
r3      = r2 + gioco_lingua;           // raggio di partenza spirale (lingua)
z_disco = gioco_assiale;               // il rotore sporge di 1 mm nella voluta
z_pale  = z_disco + disco_s;
h_int   = z_pale + pala_h + gioco_assiale; // altezza interna voluta

function Rspir(t) = r3 + crescita * t / 360;

// ======================================================================
//  GIRANTE
// ======================================================================
// pala come spirale logaritmica: phi(r) = -ln(r/r1)/tan(beta)
function phi(r) = -ln(r / r_pala_in) / tan(beta_deg) * 180 / PI;

module pala2d() {
    N = 40;
    rr = [for (i = [0:N]) r_pala_in + (r2 - r_pala_in) * i / N];
    lato_a = [for (r = rr) let(a = phi(r) + (pala_s/2) / r * 180/PI) [r*cos(a), r*sin(a)]];
    lato_b = [for (i = [N:-1:0]) let(r = rr[i], a = phi(r) - (pala_s/2) / r * 180/PI) [r*cos(a), r*sin(a)]];
    union() {
        polygon(concat(lato_a, lato_b));
        // bordo d'ingresso arrotondato
        translate([r_pala_in, 0]) circle(d = pala_s, $fn = 24);
    }
}

module girante() {
    difference() {
        union() {
            cylinder(d = D2, h = disco_s);                       // disco
            cylinder(d = mozzo_d, h = disco_s + mozzo_h);         // mozzo
            // raccordo disco/mozzo
            translate([0,0,disco_s]) cylinder(d1 = mozzo_d + 8, d2 = mozzo_d, h = 2);
            for (i = [0:n_pale-1])
                rotate(i * 360 / n_pale)
                    linear_extrude(disco_s + pala_h) pala2d();
        }
        // foro albero
        translate([0,0,-1]) cylinder(d = albero_foro_d, h = 50);
        // fori viti rotore + lamature dal lato aspirazione
        for (i = [0:rotore_fori_n-1]) rotate(45 + i * 360 / rotore_fori_n)
            translate([rotore_fori_pcd/2, 0, 0]) {
                translate([0,0,-1]) cylinder(d = rotore_fori_d, h = 50, $fn = 32);
                translate([0,0,2]) cylinder(d = svasatura_d, h = 50, $fn = 32);
            }
    }
}

// ======================================================================
//  VOLUTA
// ======================================================================
module cavita2d() {
    pts = [for (t = [0:3:360]) [Rspir(t) * cos(t), Rspir(t) * sin(t)]];
    union() {
        polygon(pts);
        // condotto d'uscita tangenziale (direzione +y)
        translate([r3, -0.01]) square([crescita, lung_uscita]);
    }
}

// posizioni torrette di chiusura (appena fuori dalla parete)
function boss_pos() = [
    for (t = [40, 130, 220, 300])
        let(r = Rspir(t) + parete + boss_d/2 - 1.5) [r*cos(t), r*sin(t)],
    [r3 + crescita + parete + boss_d/2 - 1.5, lung_uscita - boss_d/2]
];

module contorno2d() {
    union() {
        offset(r = parete) cavita2d();
        for (p = boss_pos()) translate(p) circle(d = boss_d, $fn = 32);
    }
}

module fori_supporto(d, svasa = false) {
    for (i = [0:supp_fori_n-1]) rotate(90 + i * 360 / supp_fori_n)
        translate([supp_fori_pcd/2, 0, 0]) {
            translate([0,0,-fondo_s-1]) cylinder(d = d, h = fondo_s + 2, $fn = 32);
            // svasatura 90 gradi sul lato interno: testa a filo
            if (svasa) translate([0,0,-1.75]) cylinder(d1 = 3.2, d2 = 6.7, h = 1.76, $fn = 32);
        }
}

module voluta_corpo() {
    difference() {
        union() {
            // parete posteriore
            translate([0,0,-fondo_s]) linear_extrude(fondo_s) contorno2d();
            // pareti laterali
            linear_extrude(h_int) difference() { contorno2d(); cavita2d(); }
        }
        // foro passaggio campana rotore
        translate([0,0,-fondo_s-1]) cylinder(d = foro_rotore_d, h = fondo_s + 2);
        fori_supporto(3.4, svasa = true);
        // fori autofilettanti torrette
        for (p = boss_pos()) translate([p[0], p[1], 0]) cylinder(d = boss_foro_corpo, h = h_int + 1, $fn = 24);
        // apertura uscita (taglia la parete di fondo del condotto)
        translate([r3, lung_uscita - 0.01, 0]) cube([crescita, parete + 2, h_int + 1]);
    }
}

module voluta_coperchio() {
    difference() {
        union() {
            linear_extrude(coperchio_s) contorno2d();
            // collare d'ingresso
            cylinder(d = D_occhio + 2 * parete, h = coperchio_s + collare_h);
        }
        translate([0,0,-1]) cylinder(d = D_occhio, h = coperchio_s + collare_h + 2);
        for (p = boss_pos()) translate([p[0], p[1], -1]) cylinder(d = boss_foro_cop, h = coperchio_s + 2, $fn = 24);
    }
}

// ======================================================================
//  SUPPORTO MOTORE (tazza): flangia contro la parete posteriore,
//  fondo con i fori della base dello statore
// ======================================================================
supp_h = motore_h - gioco_assiale - fondo_s;   // dalla base statore alla faccia esterna parete
supp_r_int = foro_rotore_d/2;

module supporto_motore() {
    // z=0: faccia della flangia che appoggia alla parete posteriore
    // (orientato per la stampa: flangia sul piatto)
    flangia_r = supp_fori_pcd/2 + 5;
    difference() {
        union() {
            // flangia
            cylinder(r = flangia_r, h = 4);
            // raccordo conico (niente sbalzi se stampato col fondo sul piatto)
            translate([0,0,4]) cylinder(r1 = flangia_r, r2 = supp_r_int + supp_parete, h = flangia_r - supp_r_int - supp_parete);
            // tubo
            cylinder(r = supp_r_int + supp_parete, h = supp_h);
            // fondo
            translate([0,0,supp_h]) cylinder(r = supp_r_int + supp_parete, h = supp_fondo_s);
        }
        // interno (spazio per la campana che ruota)
        translate([0,0,-1]) cylinder(r = supp_r_int, h = supp_h + 1);
        // foro centrale fondo
        translate([0,0,supp_h - 1]) cylinder(d = base_foro_centro_d, h = supp_fondo_s + 2);
        // fori base statore (schema a croce)
        for (k = [0:len(base_fori_pcd)-1]) for (j = [0:1])
            rotate(k * 90 + j * 180)
                translate([base_fori_pcd[k]/2, 0, supp_h - 1]) {
                    cylinder(d = 3.3, h = supp_fondo_s + 2, $fn = 24);
                    translate([0,0,supp_fondo_s + 1 - 3]) cylinder(d = 6, h = 4, $fn = 24); // lamatura testa
                }
        // fori flangia
        for (i = [0:supp_fori_n-1]) rotate(90 + i * 360 / supp_fori_n)
            translate([supp_fori_pcd/2, 0, -1]) cylinder(d = 3.4, h = 20, $fn = 24);
        // finestre raffreddamento / passaggio cavi
        for (i = [0:2]) rotate(30 + i * 120)
            translate([0, 0, 6 + (supp_h - 9)/2])
                rotate([0, 90, 0]) hull() {
                    translate([-(supp_h - 12)/2 + 4, 0, 0]) cylinder(d = 8, h = 60, $fn = 24);
                    translate([ (supp_h - 12)/2 - 4, 0, 0]) cylinder(d = 8, h = 60, $fn = 24);
                }
    }
}

// motore indicativo (solo per l'assieme)
module motore_fantasma() {
    color("dimgray", 0.6) {
        translate([0,0,z_disco - motore_h]) cylinder(d = motore_d, h = motore_h);
        translate([0,0,z_disco - motore_h - 6]) cylinder(d = 4, h = 6);
    }
}

// ======================================================================
//  SELEZIONE PARTE
// ======================================================================
module assieme(esp = 0) {
    color("orange") translate([0,0,z_disco + esp]) girante();
    color("lightsteelblue") voluta_corpo();
    color("lightsteelblue", 0.55) translate([0,0,h_int + 2.2*esp]) voluta_coperchio();
    color("seagreen") translate([0,0,-fondo_s - esp]) mirror([0,0,1]) supporto_motore();
    translate([0,0,-esp*0.5]) motore_fantasma();
}

if (parte == "girante")               girante();
else if (parte == "voluta_corpo")     translate([0,0,fondo_s]) voluta_corpo();
else if (parte == "voluta_coperchio") voluta_coperchio();
else if (parte == "supporto_motore")  translate([0,0,supp_h + supp_fondo_s]) mirror([0,0,1]) supporto_motore();
else if (parte == "esploso")          assieme(25);
else                                  assieme(0);

echo(str("Altezza interna voluta: ", h_int, " mm; uscita ", crescita, "x", h_int, " mm"));
echo(str("Ingombro supporto motore: ", supp_h + supp_fondo_s, " mm sotto la voluta"));
