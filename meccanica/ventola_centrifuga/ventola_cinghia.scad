// =====================================================================
//  Ventola centrifuga AD ALTA VELOCITA' con moltiplicatore a cinghia
//  Motore: MultiMate MT4108 370KV su 4S  ->  cinghia GT2 80T:20T (4:1)
//  -> girante Ø95 a ~16-18.000 giri/min -> circa 4-6 kPa di depressione
//
//  Parti:  parte = "girante" | "voluta_corpo" | "voluta_coperchio"
//                | "telaio" | "puleggia_motore" | "assieme" | "esploso"
//
//  Da comprare: 2 cuscinetti 608 (8x22x7), barra filettata M8 ~100 mm
//  (oppure vite M8x100), dadi/rondelle M8, puleggia GT2 20 denti foro 8 mm,
//  cinghia GT2 6 mm CHIUSA da 200 mm.
//
//  z=0: faccia interna della parete posteriore della voluta. Aria da +z.
//  Unita': mm
// =====================================================================

parte = "assieme";

/* [Motore - DA MISURARE E CONFERMARE] */
motore_d        = 46.5;
motore_h        = 25;      // base statore -> faccia campana
rotore_fori_pcd = 16;      // 4 x M3 sulla campana
base_fori_pcd   = [25, 19];// M3 a croce: prima coppia lungo l'asse della cinghia
base_foro_centro_d = 8;  // passaggio albero/seeger sotto la base

/* [Trasmissione GT2] */
denti_motore  = 80;        // puleggia stampata sulla campana
denti_ventola = 20;        // puleggia metallica commerciale, foro 8
cinghia_L     = 200;       // cinghia chiusa GT2
cinghia_largh = 6;
regolazione   = 3;         // corsa asole tensionamento (+/-)

/* [Albero e cuscinetti] */
albero_d   = 8;            // M8 / tondo 8
cusc_D     = 22.15;        // 608: sede con leggero gioco per PETG
cusc_B     = 7;
tubo_L     = 30;           // distanza parete voluta - piastra (interasse cuscinetti)

/* [Girante] */
D2        = 95;
D_occhio  = 40;
r_pala_in = 17;
n_pale    = 9;
beta_deg  = 30;
pala_s    = 2.2;
pala_h    = 10;
disco_s   = 3.2;
mozzo_d   = 24;
mozzo_h   = 6;             // mozzo lungo: buona presa sull'albero

/* [Voluta] */
gioco_assiale = 0.8;
gioco_lingua  = 3.5;
crescita      = 22;
lung_uscita   = 30;
parete        = 2.6;
fondo_s       = 4;
coperchio_s   = 3.5;
collare_h     = 10;
boss_d        = 8;
foro_albero_parete = 14;
telaio_fori_pcd = 44;      // 3 viti M3 svasate parete->telaio

$fn = 96;

// ------------------------- derivate -------------------------
PI_ = 3.14159265;
pd_m = denti_motore  * 2 / PI_;   // diametri primitivi GT2 (passo 2 mm)
pd_v = denti_ventola * 2 / PI_;
// interasse dalla lunghezza cinghia: L = 2C + pi(D+d)/2 + (D-d)^2/(4C)
_a = 2; _b = PI_*(pd_m+pd_v)/2 - cinghia_L; _c = pow(pd_m-pd_v,2)/4;
interasse = (-_b + sqrt(_b*_b - 4*_a*_c)) / (2*_a);

r2 = D2/2;
r3 = r2 + gioco_lingua;
z_disco = gioco_assiale;
z_pale  = z_disco + disco_s;
h_int   = z_pale + pala_h + gioco_assiale;
z_piastra = -fondo_s - tubo_L;     // faccia superiore piastra telaio
piastra_s = 6;
z_campana = z_piastra - piastra_s - motore_h; // faccia della campana (rivolta in basso)
puleggia_h = cinghia_largh + 3;

function Rspir(t) = r3 + crescita * t / 360;
function phi(r) = -ln(r / r_pala_in) / tan(beta_deg) * 180 / PI_;

// ======================================================================
//  GIRANTE (stampa: disco sul piatto, 100% riempimento consigliato)
// ======================================================================
module pala2d() {
    N = 40;
    rr = [for (i = [0:N]) r_pala_in + (r2 - r_pala_in) * i / N];
    a = [for (r = rr) let(f = phi(r) + (pala_s/2)/r*180/PI_) [r*cos(f), r*sin(f)]];
    b = [for (i = [N:-1:0]) let(r = rr[i], f = phi(r) - (pala_s/2)/r*180/PI_) [r*cos(f), r*sin(f)]];
    union() { polygon(concat(a, b)); translate([r_pala_in, 0]) circle(d = pala_s, $fn = 24); }
}

module girante() {
    difference() {
        union() {
            // disco leggermente piu' spesso al centro (meno sforzo al mozzo)
            cylinder(d = D2, h = disco_s);
            cylinder(d1 = D2*0.6, d2 = mozzo_d, h = disco_s + 2);
            cylinder(d = mozzo_d, h = mozzo_h + disco_s);
            for (i = [0:n_pale-1]) rotate(i * 360 / n_pale)
                linear_extrude(disco_s + pala_h) pala2d();
        }
        translate([0,0,-1]) cylinder(d = albero_d + 0.3, h = 50);
    }
}

// ======================================================================
//  VOLUTA
// ======================================================================
module cavita2d() {
    pts = [for (t = [0:3:360]) [Rspir(t)*cos(t), Rspir(t)*sin(t)]];
    union() { polygon(pts); translate([r3, -0.01]) square([crescita, lung_uscita]); }
}
function boss_pos() = [
    for (t = [40, 130, 220, 300]) let(r = Rspir(t) + parete + boss_d/2 - 1.5) [r*cos(t), r*sin(t)],
    [r3 + crescita + parete + boss_d/2 - 1.5, lung_uscita - boss_d/2]
];
module contorno2d() {
    offset(r = parete) cavita2d();
    for (p = boss_pos()) translate(p) circle(d = boss_d, $fn = 32);
}

module voluta_corpo() {
    difference() {
        union() {
            translate([0,0,-fondo_s]) linear_extrude(fondo_s) contorno2d();
            linear_extrude(h_int) difference() { contorno2d(); cavita2d(); }
        }
        translate([0,0,-fondo_s-1]) cylinder(d = foro_albero_parete, h = fondo_s + 2);
        // viti svasate verso il telaio (testa a filo dentro la voluta)
        for (i = [0:2]) rotate(90 + i*120) translate([telaio_fori_pcd/2, 0, 0]) {
            translate([0,0,-fondo_s-1]) cylinder(d = 3.4, h = fondo_s + 2, $fn = 24);
            translate([0,0,-1.75]) cylinder(d1 = 3.2, d2 = 6.7, h = 1.76, $fn = 24);
        }
        for (p = boss_pos()) translate([p[0], p[1], 0]) cylinder(d = 2.7, h = h_int + 1, $fn = 24);
        translate([r3, lung_uscita - 0.01, 0]) cube([crescita, parete + 2, h_int + 1]);
    }
}

module voluta_coperchio() {
    difference() {
        union() {
            linear_extrude(coperchio_s) contorno2d();
            cylinder(d = D_occhio + 2*parete, h = coperchio_s + collare_h);
        }
        translate([0,0,-1]) cylinder(d = D_occhio, h = 50);
        for (p = boss_pos()) translate([p[0], p[1], -1]) cylinder(d = 3.4, h = coperchio_s + 2, $fn = 24);
    }
}

// ======================================================================
//  TELAIO: tubo portacuscinetti + piastra motore con asole
//  coordinate locali: z=0 faccia che tocca la voluta, cresce verso il basso
//  (stampa: piastra sul piatto -> si esporta capovolto)
// ======================================================================
tubo_De = cusc_D + 8;

module asola(x, d, h) {
    hull() for (s = [-1, 1]) translate([x + s*regolazione, 0, 0]) cylinder(d = d, h = h, $fn = 24);
}

module telaio() {
    lungh = interasse + motore_d/2 + 8;
    difference() {
        union() {
            // tubo cuscinetti
            cylinder(d = tubo_De, h = tubo_L + piastra_s);
            // flangia verso la voluta (con raccordo a 45 gradi, stampabile)
            cylinder(r = telaio_fori_pcd/2 + 5, h = 4);
            translate([0,0,4]) cylinder(r1 = telaio_fori_pcd/2 + 5, r2 = tubo_De/2, h = telaio_fori_pcd/2 + 5 - tubo_De/2);
            // piastra motore
            translate([0,0,tubo_L]) hull() {
                cylinder(d = tubo_De + 6, h = piastra_s);
                translate([interasse, 0, 0]) cylinder(d = motore_d + 10, h = piastra_s);
            }
            // nervature tubo-piastra
            for (s = [-1, 1]) translate([0, s*1.5 - 1.5, tubo_L*0.35])
                hull() {
                    translate([0, 0, tubo_L*0.65 - 0.01]) cube([interasse - 16, 3, 0.01]);
                    cube([tubo_De/2, 3, 0.01]);
                }
        }
        // sedi cuscinetti alle due estremita' + passaggio albero
        translate([0,0,-1]) cylinder(d = albero_d + 2, h = 100);
        translate([0,0,-0.01]) cylinder(d = cusc_D, h = cusc_B + 0.01);
        translate([0,0,tubo_L + piastra_s - cusc_B]) cylinder(d = cusc_D, h = cusc_B + 1);
        // fori flangia
        for (i = [0:2]) rotate(90 + i*120) translate([telaio_fori_pcd/2, 0, -1]) cylinder(d = 3.4, h = 30, $fn = 24);
        // asole motore (tensionamento cinghia lungo x)
        translate([0,0,tubo_L - 1]) {
            asola(interasse, base_foro_centro_d, piastra_s + 2);
            for (k = [0:len(base_fori_pcd)-1]) for (j = [0:1])
                let(a = k*90 + j*180, r = base_fori_pcd[k]/2)
                translate([r*cos(a), r*sin(a), 0]) asola(interasse, 3.4, piastra_s + 2);
        }
        // alleggerimento/visione cinghia
        translate([0,0,tubo_L - 1]) hull() {
            translate([tubo_De/2 + 6, 0, 0]) cylinder(d = 6, h = piastra_s + 2);
            translate([interasse - motore_d/2 - 3, 0, 0]) cylinder(d = 6, h = piastra_s + 2);
        }
    }
}

// ======================================================================
//  PULEGGIA MOTORE GT2 (stampata, si avvita sulla campana con 4 x M3)
// ======================================================================
module gt2_puleggia(denti, h) {
    od = denti * 2 / PI_ - 0.508;
    difference() {
        cylinder(d = od, h = h, $fn = denti*4);
        for (i = [0:denti-1]) rotate(i * 360 / denti)
            translate([od/2, 0, -1]) hull() {
                translate([-0.2, 0, 0]) cylinder(r = 0.555, h = h + 2, $fn = 16);
                translate([0.6, 0, 0]) cylinder(r = 0.9, h = h + 2, $fn = 16);
            }
    }
}

module puleggia_motore() {
    flangia = 1.5;
    od = pd_m - 0.508;
    difference() {
        union() {
            cylinder(d = od + 4, h = flangia);                 // flangia lato campana
            translate([0,0,flangia]) gt2_puleggia(denti_motore, cinghia_largh + 1);
            translate([0,0,flangia + cinghia_largh + 1]) cylinder(d1 = od, d2 = od + 4, h = 1.5); // flangia esterna smussata (stampabile)
        }
        translate([0,0,-1]) cylinder(d = 8, h = 30);
        for (i = [0:3]) rotate(45 + i*90) translate([rotore_fori_pcd/2, 0, -1]) {
            cylinder(d = 3.3, h = 30, $fn = 24);
            translate([0,0,4]) cylinder(d = 6.2, h = 30, $fn = 24);
        }
        // alleggerimenti
        for (i = [0:5]) rotate(i*60 + 30) translate([16, 0, -1])
            cylinder(d = 7, h = 30, $fn = 32);
    }
}

// ------------------------- fantasmi per l'assieme -------------------------
module fantasmi() {
    // motore appeso sotto la piastra, campana in basso
    color("dimgray", 0.7) translate([interasse, 0, z_campana]) cylinder(d = motore_d, h = motore_h);
    // albero M8
    color("silver") translate([0,0,z_campana - puleggia_h - 2]) cylinder(d = albero_d, h = -(z_campana - puleggia_h - 2) + z_pale + mozzo_h + 6);
    // puleggia 20T commerciale
    color("silver") translate([0,0,z_campana - puleggia_h]) cylinder(d = pd_v + 2, h = puleggia_h);
    // cinghia
    color("black") translate([0,0,z_campana - cinghia_largh - 1.5]) linear_extrude(cinghia_largh)
        difference() {
            hull() { circle(d = pd_v + 1.5); translate([interasse, 0]) circle(d = pd_m + 1.5); }
            hull() { circle(d = pd_v - 0.5); translate([interasse, 0]) circle(d = pd_m - 0.5); }
        }
}

module assieme(e = 0) {
    color("orange") translate([0,0,z_disco + e]) girante();
    color("lightsteelblue") voluta_corpo();
    color("lightsteelblue", 0.5) translate([0,0,h_int + 2.2*e]) voluta_coperchio();
    color("seagreen") translate([0,0,-fondo_s - e]) mirror([0,0,1]) telaio();
    color("tomato") translate([interasse, 0, z_campana - 2*e]) mirror([0,0,1]) puleggia_motore();
    translate([0,0,-1.5*e]) fantasmi();
}

if      (parte == "girante")          girante();
else if (parte == "voluta_corpo")     translate([0,0,fondo_s]) voluta_corpo();
else if (parte == "voluta_coperchio") voluta_coperchio();
else if (parte == "telaio")           translate([0,0,tubo_L + piastra_s]) mirror([0,0,1]) telaio();
else if (parte == "puleggia_motore")  puleggia_motore();
else if (parte == "esploso")          assieme(25);
else                                  assieme(0);

echo(str("Interasse pulegge: ", interasse, " mm (cinghia ", cinghia_L, " mm)"));
echo(str("Rapporto: ", denti_motore/denti_ventola, ":1"));
