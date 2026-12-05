// =====================================================================
//  ROBOT ASPIRAPOLVERE - BOZZA DI ASSEMBLAGGIO COMPLETO (ingombri)
//
//  Serve a capire gli spazi: le parti note (motori TT, RS-445PA, ventola
//  a cinghia MT4108) sono modellate con le loro misure, l'elettronica non
//  ancora inventariata e' fatta con scatole segnaposto.
//
//  Sistema di riferimento:  x = avanti,  y = sinistra,  z = alto.
//  z = 0 e' il pavimento. Origine al centro del robot. Unita': mm
//
//  Viste / parti (-D 'vista="..."'):
//    "assieme"   tutto, carrozzeria trasparente
//    "interni"   tutto tranne carrozzeria e paraurti
//    "varco"     vista frontale con un passaggio da 300 mm
//    "carrozzeria" | "paraurti" | "telaio_base" | "cassetto"  (singole parti)
// =====================================================================

use <../ventola_centrifuga/ventola_cinghia.scad>

vista          = "assieme";
quote          = true;      // mostra le quote
alpha_scocca   = 0.28;      // trasparenza carrozzeria nelle viste
modulo_baia    = "cassetto";// "cassetto" (polvere) | "mop" (lavaggio, futuro)

/* [Vincoli generali] */
varco          = 300;       // passaggio da attraversare
// stazioni della carrozzeria: [x, mezza larghezza, quota del tetto]
// (la larghezza massima = 2 * max mezza larghezza)
stazioni = [
    [ 156, 112,  52],   // muso basso, subito dietro il paraurti
    [ 130, 128,  62],
    [  95, 130,  76],
    [  10, 130,  94],
    [ -30, 130, 136],   // gobba della ventola (stack a cinghia alto 104)
    [-142, 130, 136],
    [-156, 118, 124],   // coda arrotondata per ruotare
    [-164, 100, 110],
    [-168,  72,  96]
];
smusso_w       = 30;        // smusso laterale del tetto (orizzontale)
smusso_h       = 22;        // smusso laterale del tetto (verticale)
rientro_basso  = 8;         // fianco che rientra verso il basso (sfaccettatura)
z_scocca       = 13;        // la carrozzeria appoggia sul telaio base
parete_scocca  = 2.5;

/* [Telaio base] */
luce_terra     = 10;        // sotto il piano del telaio
telaio_s       = 3;
z_piano        = luce_terra + telaio_s;   // 13: faccia superiore del telaio

/* [Trazione: 4 motoriduttori TT gialli, skid steer] */
ruota_d        = 65;
ruota_l        = 26;
y_ruota        = 115;       // centro ruota (faccia esterna a 128)
x_asse_ant     = 40;
x_asse_post    = -110;
tt_corpo       = [70, 18.8, 22.5];   // lungo x, spessore y, altezza z
tt_albero_da_estremo = 11;            // albero a 11 mm dalla testa del riduttore
tt_y_interno   = 81;        // faccia interna del motore TT

/* [Spazzola centrale + RS-445PA] */
spazz_x        = 125;
spazz_d        = 45;
spazz_l        = 160;
spazz_z        = 22;
rs445_d        = 27.7;
rs445_l        = 38;
rs445_y        = -98;
rs445_z        = 36;        // sopra l'asse spazzola: vite senza fine

/* [Cassetto polvere / baia moduli] */
baia_x         = [14, 96];
baia_y         = 76;        // mezza larghezza
baia_z         = [10, 64];
cass_parete    = 2;

/* [Batteria ed elettronica (SEGNAPOSTO)] */
batt           = [34, 105, 30];  // 4S LiPo 2200 mAh tipica
batt_pos       = [-33, -52.5, 14];
arduino        = [53.3, 101.6, 15]; // Arduino Mega (il piu' grande; un Uno ci sta comodo)
arduino_pos    = [-42, -5, 50];
l298n          = [43, 43, 27];
l298n_pos      = [-128, 82, 68];
esc            = [55, 26, 12];
esc_pos        = [-140, -108, 68];
buck           = [43, 21, 14];
buck_pos       = [-88, -103, 48];
mosfet         = [33, 24, 12];
mosfet_pos     = [-80, 82, 48];

/* [Ventola a cinghia] */
ventola_xy     = [-105, -8];
ventola_z0     = 90;        // z del fondo voluta -> campana motore a z 14
ventola_rot    = 90;        // uscita verso il retro, lato sinistro

/* [Paraurti] */
paraurti_x     = [156, 170];
paraurti_z     = [12, 50];
paraurti_s     = 4;

$fn = 48;

// ------------------------- derivate -------------------------
L_tot = paraurti_x[1] - stazioni[len(stazioni)-1][0];
W_tot = 2 * max([for (s = stazioni) s[1]]);
H_tot = max([for (s = stazioni) s[2]]);
echo(str("INGOMBRO: lunghezza ", L_tot, "  larghezza ", W_tot, "  altezza ", H_tot,
         "  margine per lato nel varco da ", varco, ": ", (varco - W_tot)/2));
vol_cass = (baia_x[1]-baia_x[0]-2*cass_parete-12) * (2*baia_y-2*cass_parete) * (baia_z[1]-baia_z[0]-2*cass_parete-8);
echo(str("Volume utile cassetto ~ ", round(vol_cass/1000), " ml"));

// =====================================================================
//  CARROZZERIA
// =====================================================================
function sezione_pts(hw, zt, z0) = let(
    zs = zt - smusso_h,
    zm = z0 + 0.42*(zs - z0))
    [[-(hw - rientro_basso), z0], [hw - rientro_basso, z0],
     [hw, zm], [hw, zs], [hw - smusso_w, zt],
     [-(hw - smusso_w), zt], [-hw, zs], [-hw, zm]];

module fetta(x, hw, zt, z0) {
    translate([x, 0, 0]) rotate([90, 0, 90])
        linear_extrude(0.01, center = true) polygon(sezione_pts(hw, zt, z0));
}

module volume_scocca(off = 0) {
    n = len(stazioni);
    for (i = [0:n-2]) hull() {
        for (j = [i, i+1]) {
            s = stazioni[j];
            xx = j == 0 ? s[0] - off : (j == n-1 ? s[0] + off : s[0]);
            fetta(xx, s[1] - off, s[2] - off, off > 0 ? z_scocca - 1 : z_scocca);
        }
    }
}

module passaruota() {
    for (xa = [x_asse_ant, x_asse_post], sy = [-1, 1])
        translate([xa, sy > 0 ? y_ruota - 22 : -(y_ruota + 38), 0]) {
            translate([0, 0, ruota_d/2]) rotate([-90, 0, 0]) cylinder(d = ruota_d + 12, h = 60);
            translate([-(ruota_d + 12)/2, 0, -1]) cube([ruota_d + 12, 60, ruota_d/2 + 1]);
        }
}

module sportello_ingombro() {   // sportello del cassetto sul tetto
    translate([baia_x[0], -70, 0]) cube([baia_x[1] - baia_x[0], 140, 300]);
}

module griglia_scarico() {      // feritoie dietro a sinistra (uscita ventola)
    for (i = [0:5]) translate([-170, 30 + i*9, 60]) cube([20, 4, 40]);
}

module scocca_piena() {
    render(convexity = 6) difference() {
        volume_scocca(0);
        volume_scocca(parete_scocca);
        passaruota();
        griglia_scarico();
    }
}

module carrozzeria() {
    color("crimson", alpha_scocca) render() difference() { scocca_piena(); sportello_ingombro(); }
    color("black", min(1, alpha_scocca + 0.2)) render() intersection() { scocca_piena(); sportello_ingombro(); }
}

// =====================================================================
//  PARAURTI (su 3 microswitch)
// =====================================================================
module paraurti_2d() {
    pts = [[170, -92], [170, 92], [152, 124], [140, 128], [140, -128], [152, -124]];
    difference() {
        polygon(pts);
        offset(delta = -paraurti_s) polygon(pts);
        translate([100, -150]) square([paraurti_x[0] + 0.5 - 100, 300]);
    }
}
module paraurti() {
    color("dimgray") intersection() {
        translate([0, 0, paraurti_z[0]]) linear_extrude(paraurti_z[1] - paraurti_z[0]) paraurti_2d();
        // spigolo superiore a cuneo
        translate([0, 0, 0]) rotate([0, -12, 0]) translate([-200, -200, -100]) cube([400, 400, 100 + paraurti_z[1] + 32]);
    }
    // microswitch
    for (y = [-70, 0, 70]) color("black") translate([paraurti_x[0] - 5, y - 6, 34]) cube([5, 12, 6]);
}

// =====================================================================
//  TELAIO BASE
// =====================================================================
module pianta_2d(rientro = rientro_basso + 2) {
    n = len(stazioni);
    polygon(concat(
        [for (i = [0:n-1]) [stazioni[i][0], stazioni[i][1] - rientro]],
        [for (i = [n-1:-1:0]) [stazioni[i][0], -(stazioni[i][1] - rientro)]]));
}
module telaio_base() {
    color("gray") translate([0, 0, luce_terra]) linear_extrude(telaio_s) difference() {
        union() { pianta_2d(); translate([paraurti_x[0]-10, -100]) square([10, 200]); }
        // apertura spazzola
        translate([spazz_x - spazz_d/2 - 3, -spazz_l/2 - 2]) square([spazz_d + 6, spazz_l + 4]);
        // baia cassetto/mop (passante)
        translate([baia_x[0], -baia_y]) square([baia_x[1] - baia_x[0], 2*baia_y]);
        // ruote
        for (xa = [x_asse_ant, x_asse_post], sy = [-1, 1])
            translate([xa - ruota_d/2 - 4, sy > 0 ? y_ruota - ruota_l/2 - 4 : -200]) square([ruota_d + 8, 200 - (y_ruota - ruota_l/2 - 4)]);
        // campana motore ventola
        translate(ventola_xy + [0, 46]) circle(d = 52);
    }
}

// =====================================================================
//  TRAZIONE
// =====================================================================
module motore_tt(dir) {   // dir = +1 il motore va verso +x dall'albero, -1 verso -x
    // corpo giallo (riduttore) + campana argento
    translate([0, 0, -tt_corpo[2]/2]) {
        color("gold") translate([dir > 0 ? -tt_albero_da_estremo : -(48 - tt_albero_da_estremo), 0, 0])
            cube([48, tt_corpo[1], tt_corpo[2]]);
        color("silver") translate([dir * (48 - tt_albero_da_estremo), tt_corpo[1]/2, tt_corpo[2]/2])
            rotate([0, dir * 90, 0]) cylinder(d = 19, h = tt_corpo[0] - 48);
    }
}

module ruota() {
    color("black") rotate([-90, 0, 0]) translate([0, 0, -ruota_l/2]) difference() {
        cylinder(d = ruota_d, h = ruota_l);
        translate([0, 0, -1]) cylinder(d = ruota_d - 22, h = ruota_l + 2);
    }
    color("gold") rotate([-90, 0, 0]) translate([0, 0, -ruota_l/2 + 3]) cylinder(d = ruota_d - 22, h = ruota_l - 6);
}

// supporto motore intercambiabile (domani modulo cingolo)
module supporto_trazione(dir) {
    color("seagreen") translate([dir > 0 ? -tt_albero_da_estremo - 6 : -(tt_corpo[0] - tt_albero_da_estremo) - 6, -4, -(ruota_d/2 - (z_piano - 0)) ])
        difference() {
            cube([tt_corpo[0] + 12, tt_corpo[1] + 8, 3]);
        }
}

module modulo_trazione(xa, lato, dir) {
    // lato = +1 sinistra, -1 destra
    y_mot = tt_y_interno;
    translate([xa, 0, ruota_d/2]) {
        translate([0, lato * y_ruota, 0]) ruota();
        translate([0, lato > 0 ? y_mot : -y_mot - tt_corpo[1], 0]) {
            motore_tt(dir);
            supporto_trazione(dir);
        }
    }
}

module trazione() {
    for (l = [-1, 1]) {
        modulo_trazione(x_asse_ant,  l, -1);   // anteriori: motore verso dietro
        modulo_trazione(x_asse_post, l, +1);   // posteriori: motore verso avanti
    }
}

// =====================================================================
//  SPAZZOLA CENTRALE + RS-445PA con vite senza fine
// =====================================================================
module spazzola() {
    translate([spazz_x, 0, spazz_z]) rotate([90, 0, 0]) {
        color("darkslategray") cylinder(d = 18, h = spazz_l + 12, center = true);
        color("orange") for (k = [0:1]) rotate(k*180)
            linear_extrude(spazz_l, center = true, twist = 160, slices = 30)
                translate([0, -1.5]) square([spazz_d/2, 3]);
    }
    // carter spazzola (aperto sotto)
    color("lightsteelblue", 0.6) translate([spazz_x, 0, 0]) difference() {
        translate([-spazz_d/2 - 3, -spazz_l/2 - 4, z_piano]) cube([spazz_d + 6, spazz_l + 8, spazz_z + spazz_d/2 + 5 - z_piano]);
        translate([-spazz_d/2 - 0.5, -spazz_l/2 - 1, -1]) cube([spazz_d + 1, spazz_l + 2, spazz_z + spazz_d/2 + 2]);
        // passaggio verso il cassetto
        translate([-spazz_d, -spazz_l/2 + 5, z_piano + 2]) cube([spazz_d/2, spazz_l - 10, 25]);
    }
    // riduttore a vite senza fine
    color("seagreen") translate([spazz_x - 14, -spazz_l/2 - 32, z_piano]) cube([28, 30, 43]);
    // motore RS-445PA (asse lungo x)
    color("silver") translate([spazz_x - 14 - rs445_l, rs445_y, rs445_z]) rotate([0, 90, 0])
        cylinder(d = rs445_d, h = rs445_l);
}

// =====================================================================
//  CASSETTO POLVERE (o modulo mop) nella baia centrale
// =====================================================================
module cassetto() {
    lx = baia_x[1] - baia_x[0]; ly = 2*baia_y; lz = baia_z[1] - baia_z[0];
    translate([baia_x[0], -baia_y, baia_z[0]]) {
        color("skyblue", 0.75) difference() {
            cube([lx, ly, lz]);
            translate([cass_parete, cass_parete, cass_parete]) cube([lx - 2*cass_parete, ly - 2*cass_parete, lz]);
            // bocca d'ingresso bassa davanti (dalla spazzola)
            translate([lx - cass_parete - 1, 12, cass_parete + 3]) cube([cass_parete + 2, ly - 24, 22]);
            // finestra uscita aria dietro, in alto a destra
            translate([-1, 14, lz - 20]) cube([cass_parete + 2, 44, 16]);
        }
        // filtro verticale prima della ventola
        color("white") translate([cass_parete + 2, cass_parete, lz - 36]) cube([6, ly - 2*cass_parete, 34]);
        // sportello di svuotamento sul fondo (cerniera dietro)
        color("royalblue") translate([2, 2, -1.5]) cube([lx - 4, ly - 4, 1.5]);
        // maniglia
        color("navy") translate([lx/2 - 15, ly/2 - 6, lz]) cube([30, 12, 6]);
    }
}

module modulo_mop() {
    lx = baia_x[1] - baia_x[0]; ly = 2*baia_y;
    translate([baia_x[0], -baia_y, 0]) {
        color("deepskyblue", 0.7) translate([0, 0, 22]) cube([lx, ly, baia_z[1] - 22]);   // serbatoio
        color("silver") translate([lx/2, 20, 30]) rotate([0, 90, 0]) cylinder(d = 24, h = 30, center = true); // pompa
        color("white") translate([2, 4, 0]) cube([lx - 4, ly - 8, 8]);     // panno microfibra
        color("gray") translate([0, 0, 8]) cube([lx, ly, 3]);
    }
}

// condotto cassetto -> bocca ventola
module condotto() {
    color("lightsteelblue", 0.45) hull() {
        translate([baia_x[0] - 6, -baia_y + 14, baia_z[1] - 20]) cube([6, 44, 16]);
        translate([ventola_xy[0], ventola_xy[1], ventola_z0 + 26]) cylinder(d = 56, h = 14);
    }
}

// =====================================================================
//  VENTOLA (modello esistente, versione a cinghia)
// =====================================================================
module ventola() {
    translate([ventola_xy[0], ventola_xy[1], ventola_z0]) rotate(ventola_rot) assieme(0);
}

// =====================================================================
//  ELETTRONICA (segnaposto)
// =====================================================================
module box(pos, dim, col, label) {
    color(col) translate(pos) cube(dim);
    if (quote) color("black") translate(pos + [dim[0]/2, dim[1]/2, dim[2] + 0.5])
        linear_extrude(0.6) text(label, size = 6, halign = "center", valign = "center");
}

module elettronica() {
    box(batt_pos,    batt,    "limegreen",  "BATT 4S");
    box(arduino_pos, arduino, "teal",       "ARDUINO");
    box(l298n_pos,   l298n,   "red",        "DRIVER");
    box(esc_pos,     esc,     "purple",     "ESC");
    box(buck_pos,    buck,    "darkorange", "BUCK");
    box(mosfet_pos,  mosfet,  "maroon",     "MOS");
    // sensori di caduta IR (TCRT5000 o simili) sotto il telaio
    for (p = [[153, 50], [153, -50], [140, 118], [140, -118], [-158, 55], [-158, -55]])
        color("blue") translate([p[0] - 5, p[1] - 5, luce_terra - 5]) cube([10, 10, 5]);
    // interruttore + presa di ricarica sul retro
    color("black") translate([-166, -40, 40]) cube([10, 14, 10]);
}

// =====================================================================
//  QUOTE
// =====================================================================
module quota(a, b, testo, h = 6) {   // in 2D (piano XY locale)
    v = b - a; L = norm(v); ang = atan2(v[1], v[0]);
    color("black") translate(a) rotate(ang) linear_extrude(0.6) {
        translate([0, -0.4]) square([L, 0.8]);
        polygon([[0, 0], [7, 2.5], [7, -2.5]]);
        translate([L, 0]) polygon([[0, 0], [-7, 2.5], [-7, -2.5]]);
        translate([L/2, 3]) text(testo, size = h, halign = "center");
    }
}

module quote_pianta() {
    zq = 160;
    translate([0, 0, zq]) {
        quota([stazioni[len(stazioni)-1][0], -W_tot/2 - 25], [paraurti_x[1], -W_tot/2 - 25], str("L ", L_tot));
        quota([paraurti_x[1] + 25, -W_tot/2], [paraurti_x[1] + 25, W_tot/2], str("W ", W_tot));
        quota([x_asse_post, W_tot/2 + 20], [x_asse_ant, W_tot/2 + 20], str("passo ", x_asse_ant - x_asse_post));
        quota([baia_x[0], -W_tot/2 - 8], [baia_x[1], -W_tot/2 - 8], str("cassetto ", baia_x[1]-baia_x[0]), 5);
        quota([spazz_x, -spazz_l/2], [spazz_x, spazz_l/2], str("spazzola ", spazz_l), 5);
    }
}

module quote_fianco() {   // nel piano XZ, letto dal lato destro (-y)
    translate([0, -W_tot/2 - 30, 0]) rotate([90, 0, 0]) {
        quota([stazioni[len(stazioni)-1][0] - 20, 0], [stazioni[len(stazioni)-1][0] - 20, H_tot], str("H ", H_tot));
        quota([paraurti_x[1] + 15, 0], [paraurti_x[1] + 15, paraurti_z[1]], str(paraurti_z[1]), 5);
        quota([stazioni[len(stazioni)-1][0], -18], [paraurti_x[1], -18], str("L ", L_tot));
        quota([x_asse_ant + 40, 0], [x_asse_ant + 40, luce_terra], str("luce ", luce_terra), 4);
    }
}

module quote_fronte() {   // nel piano YZ, letto da davanti
    translate([paraurti_x[1] + 40, 0, 0]) rotate([90, 0, 90]) {
        quota([-W_tot/2, -18], [W_tot/2, -18], str("W ", W_tot));
        quota([-varco/2, H_tot + 25], [varco/2, H_tot + 25], str("varco ", varco));
        quota([W_tot/2 + 8, 0], [W_tot/2 + 8, H_tot], str("H ", H_tot), 5);
    }
}

module varco_ostacoli() {   // due "mobili" ai lati del passaggio
    for (s = [-1, 1]) color("burlywood", 0.8)
        translate([-60, s > 0 ? varco/2 : -varco/2 - 40, 0]) cube([120, 40, 200]);
    color("tan", 0.5) translate([-200, -250, -2]) cube([420, 500, 2]);
}

// =====================================================================
module interni() {
    telaio_base();
    trazione();
    spazzola();
    if (modulo_baia == "mop") modulo_mop(); else cassetto();
    condotto();
    ventola();
    elettronica();
}

if (vista == "carrozzeria")      scocca_piena();
else if (vista == "paraurti")    paraurti();
else if (vista == "telaio_base") telaio_base();
else if (vista == "cassetto")    cassetto();
else if (vista == "interni")     { interni(); if (quote) quote_pianta(); }
else if (vista == "varco")       { interni(); paraurti(); carrozzeria(); varco_ostacoli(); if (quote) quote_fronte(); }
else if (vista == "fianco")      { interni(); paraurti(); carrozzeria(); if (quote) quote_fianco(); }
else if (vista == "pianta")      { interni(); paraurti(); carrozzeria(); if (quote) quote_pianta(); }
else                             { interni(); paraurti(); carrozzeria(); }
