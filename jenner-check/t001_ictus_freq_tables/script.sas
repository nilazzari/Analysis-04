/* Stand-in for the survey extract: libname + fixed-width read replaced by simulated rows
   with the variable names the script uses (the original needs file_std_salute13_b.dat). */
libname prova2 ".";

data prova2.salute2013;
  do i = 1 to 100;
    sesso = 1 + mod(i, 2);
    eta   = 60 + mod(i * 7, 31);
    ictus = 1 + (mod(i * 5, 7) < 3);
    fumo  = 1 + mod(floor(i / 2), 3);
    iper  = 1 + mod(floor(i / 3), 3);
    cuore = 1 + mod(floor(i / 5), 3);
    peso  = 55 + mod(i * 3, 40);
    stat  = 150 + mod(i * 5, 35);
    mcs   = 20 + mod(i * 11, 50);
    MH    = 15 + mod(i * 13, 75);
    if mod(i, 3) = 0 then evdol1 = 1; else evdol1 = .;
    if mod(i, 4) = 0 then iposo1 = 3; else iposo1 = .;
    output;
  end;
run;

proc format;
value age
0-4 = "0-4" 
5-9 = "5-9" 
10-14 = "10-14" 
15-19 = "15-19" 
20-24 = "20-24" 
25-29 = "25-29" 
30-34 = "30-34" 
35-39 = "35-39" 
40-44 = "40-44" 
45-49 = "45-49" 
50-54 = "50-54"
55-59 = "55-59"
60-64 = "60-64"
65-69 = "65-69"
70-74 = "70-74"
75-79 = "75-79"
80-84 = "80-84"
85-89 = "85-89"
90-high ="90 e oltre";

 value sex
1="Maschi"
2="Femmine";

value sino
1="No"
2="Si";

value newictus
1="2_No"
2="1_Si, almeno un episodio";

value prepass
0="Non ne ha mai sofferto o ne ha sofferto in passato"  
             /*0 = mai stato malato o era malato in passato */
1="Ne soffre attualmente";    /*1= attualmente malato */

value smoke
1="Fuma"
2-3="Mai fumato o fumava in passato";

value newsmoke
1-2="Fuma o ha fumato in passato"
3="Mai fumato";

value obeso
low-<30="Non obeso"
30-high="Obeso";

value dieta
1="Segue una dieta iposodica"
0="Non segue una dieta iposodica";
 
value MH
low-<26="1_MH minore di 25"
26-<76="2_25 =<MH =<75"
76-high="3_MH maggiore di 75";

value MCS
low-<26="1_MCS minore di 25"
26-<56="2_25=<MCS=<55"
56-high="3_MCS maggiore di 55";

value suffer
0="No evento doloroso negli ultimi tre anni"
1="Almeno un evento doloroso negli ultimi tre anni";

/* dataset con tutte le classi di età */
data prova2.completo;
set prova2.salute2013;
keep sesso eta ictus fumo iper bmi cuore mcs MH EVDOL1 iposo1
     maschio cardiac ipertens new_cardiac new_ipertens dolor;
bmi=peso/((stat/100)**2);

/* dataset con età>=70 */
data prova2.anziani;
set prova2.salute2013;
keep sesso eta ictus fumo iper bmi cuore mcs MH EVDOL1 iposo1
     maschio cardiac ipertens new_cardiac new_ipertens dolor sodio;
bmi=peso/((stat/100)**2);
where eta>=70;

/* Nuove variabili */
if sesso=1 then maschio=1;
else if sesso=2 then maschio=0;

if evdol1=1 then dolor=0;       /* 0: non ha subito eventi dolorosi negli ultimi 3 anni */
 else if evdol1=. then dolor=1;   /* 1: ha subito un qualche tipo di evento doloroso
                                     negli ultimi 3 anni */
                                    
if iposo1=3 then sodio=1;        /* 1: dieta iposodica */
 else if iposo1=. then sodio=0;  /* 0: non segue una dieta iposodica (ma non è detto che
                                    segua un regime alimentare ad alto consumo di sale */

array vett(2) cuore iper;
array riskfac(2) cardiac ipertens;
do i=1 to 2;
if vett(i) in (1,2) then riskfac(i)=0;          /*mai sofferto la malattia o ha avuto la
                                                 malattia in passato */
   else if vett(i) in (3) then riskfac(i)=1;    /* ha attualmente la malattia */
end;

array arr(2) cuore iper;
array newmal(2) new_cardiac new_ipertens;
do i=1 to 2;
if arr(i) in (1) then newmal(i)=0;            /*mai sofferto la malattia */
   else if arr(i) in (2,3) then newmal(i)=1;  /* ha attualmente la malattia o l'ha 
                                                   avuta in passato*/
end;
run;

ods graphics on;
proc freq data=prova2.anziani order=formatted;
tables ictus*(sesso eta cardiac ipertens bmi fumo sodio dolor mcs mh)/nopercent norow chisq 
                 relrisk plots(only)=freqplot(twoway=cluster);
format ictus newictus. eta age. cardiac prepass. ipertens prepass. fumo newsmoke.
sodio dieta. dolor suffer. sesso sex. bmi obeso. mh MH. mcs MCS.;
run;
ods graphics off;
