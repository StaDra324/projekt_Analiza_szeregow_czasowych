*** KOD DO PROJEKTU ZALICZENIOWEGO ASC ***

***		      SZEREG NIESEZONOWY 	   ***

*========================================*

clear all

/* ustawienie katalogu roboczego z danymi */
cd "C:\Users\stas\Desktop\Moje foldery\STUDIA\3_rok\ASC\projekt\dane" 

/* import danych */
import delimited dlug_publiczny.csv 

/* opis zawartosci pliku */
describe 

/* obejrzenie formatu vertical (docelowo ma być data)*/
list vertical in 1/5


/* STWORZENIE ZMIENNEJ CZASOWEJ */

	/* zmiana stringa na datę */
gen data = date(vertical, "MDY")
format data %td

	/* wyciągnięcie kwartałów */
gen kwartal = qofd(data)
format kwartal %tq

	/* ustawienie wymiaru czasowego */
tsset kwartal
tsline dlug_w_milionach

	/* usunięcie niepotrzebnych zmiennych */
drop vertical
drop data


/* TESTOWANIE STACJONARNOŚCI */

	/* Oryginalna zmienna */
	
	/* test DF z trendem*/
dfuller dlug_w_milionach, trend reg  

	/* regresja ręcznie */
gen trend=_n
reg d.dlug_w_milionach l.dlug_w_milionach trend

	/* test BG */
bgodfrey, lags(1/4) 
		/* brak podstaw do odrzucenia H0, więc
			 można interpretować DF */
	/* test KPSS */
kpss dlug_w_milionach
					 
	/* w DF i KPSS wyszło, że zmienna niestacjonarna, więc
	     teraz trzeba zbadać stopień zintegrowania */
		
	/* Zmienna zróżnicowana jednokrotnie */
	
	/* wygenerowanie zmiennej zróżnicowanej */
gen d_dlug_w_mil=d.dlug_w_milionach
tsline d_dlug_w_mil

	/* test DF ze stałą*/
dfuller d_dlug_w_mil, reg

	/* regresja ręcznie, badamy zróżnicowaną więc regresja
	     podwójnie zróżnicowanej na jednokrotnie zróżnico-
		 wanej opóźnionej */
reg d.d_dlug_w_mil d.l.dlug_w_milionach

	/* test BG */
bgodfrey, lags(1/4) 
		/* brak podstaw do odrzucenia H0, więc
			 można interpretować DF */
			 
	/* test KPSS bez trendu */
kpss d_dlug_w_mil, notrend			 
			 			 
	/* dla zmiennej zróżnicowanej test DF wskazuje na
		 stacjonarność, a test KPSS na niestacjonarność */

	/* Zmienna zróżnicowana dwukrotnie */

	/* wygenerowanie zmiennej zróżnicowanej */
gen d2_dlug_w_mil=d.d.dlug_w_milionach
tsline d2_dlug_w_mil
	/* test DF */
dfuller d2_dlug_w_mil, nocons reg
	/* regresja ręcznie, badamy zróżnicowaną dwukrotnie
		 więc regresja potrójnie zróżnicowanej na dwu-
		 krotnie zróżnicowanej opóźnionej */
reg d.d2_dlug_w_mil d.d.l.dlug_w_milionach, nocons
	/* test BG */
bgodfrey, lags(1/4) 
		/* odrzucamy H0, więc nie można interpretować DF i
		     trzeba zrobić ADF */
			 
	/* test ADF */
dfuller d2_dlug_w_mil, nocons reg lags(2)

	/* regresja ręcznie */
reg d.d2_dlug_w_mil d.d.l.dlug_w_milionach d.d.d.l.dlug_w_milionach d.d.d.l2.dlug_w_milionach, nocons

	/* test BG */
bgodfrey, lags(1/4)

	/* przy 2 rozszerzeniach BG przechodzi, więc udało się 
	     potwierdzić stacjonarność dla zmiennej zróżnico-
		 wanej dwukrotnie zarówno testem ADF jaki i KPSS */
		 
	/* zatem na podstawie analizy stacjonarności zawyroko-
	     wać można, że zmienna jest niestacjonarna, zinte-
		 growana w stopniu 1 lub 2 */			

/* SPRAWDZENIE CZY ZMIENNA JEST BIAŁYM SZUMEM */	 

	/* test Ljunga-Boxa */
wntestq dlug_w_milionach
wntestq d_dlug_w_mil 
wntestq d2_dlug_w_mil 
	
		/* szereg oryginalny nie jest białym szumem, ale oba zróżnico-
			 wane już tak, chociaż jednokrotnie na granicy, więc można
			 ewentualnie spróbować jeszcze coś pokminić (zobaczyć czy
			 ARIMA wyjdzie nieistotna)*/

/* MODEL ARIMA */
			 
	/* Zmienna zróżnicowana jednokrotnie */

	/* Metoda Boxa-Jenkinsa */

	/* wykres ACF */
ac d_dlug_w_mil, name(acfd_dlug_w_mil) 

	/* wykres PACF */
pac d_dlug_w_mil, name(pacfd_dlug_w_mil) 

	/* jednoczesne wyswietlenie wykresów */
graph combine acfd_dlug_w_mil pacfd_dlug_w_mil 

	/* Kryteria informacyjne */

arima d_dlug_w_mil, arima(1,1,1)
estat ic 
estimates store arima111

arima d_dlug_w_mil, arima(1,1,0)
estat ic
estimates store arima110

arima d_dlug_w_mil, arima(0,1,1)	 
estat ic
estimates store arima011

arima d_dlug_w_mil, arima(0,1,0)
estat ic
estimates store arima010
		 
	/* porównanie kryteriów informacyjnych */
estimates stats arima111 arima110 arima011 arima010

	/* Procedura od ogółu do szczegółu testem LR */
	
	/*
	model 111 vs 110
2(-707.6394 - (-714.0052))  > 3.8415 

	model 111 vs 011
2(-707.6394 - (-707.9502))  < 3.8415    tylko tu nie odrzucamy H0

	model 111 vs 010
2(-707.6394 - (-718.9254))  > 5.9915
	*/

	/* Estymacja, weryfikacja i prognozowanie */

	/* estymacja */
arima dlug_w_milionach, arima(0,1,1)

	/* weryfikacja */
predict e011, residuals
wntestq e011

	/* prognozowanie */
predict arima011_y1, y
predict arima011_ydyn1, y dynamic(tq(2024q4))

	/* wykres prognozy */
tsline dlug_w_milionach arima011_y1 arima011_ydyn1 if kwartal > tq(2023q1), xline(259)

	/* Błędy prognoz */
	
	/* wygenerowanie reszt */
gen err_one = dlug_w_milionach - arima011_y1
gen err_dyn = dlug_w_milionach - arima011_ydyn1

	/* MAE */
gen ae_one = abs(err_one)
gen ae_dyn = abs(err_dyn)

sum ae_one if kwartal >= tq(2024q4)
sum ae_dyn if kwartal >= tq(2024q4)

	/* RMSE */
gen se_one = err_one^2
gen se_dyn = err_dyn^2

sum se_one if kwartal >= tq(2024q4)
display sqrt(r(mean))

sum se_dyn if kwartal >= tq(2024q4)
display sqrt(r(mean))


	/* MAPE */
gen ape_one = 100*abs(err_one/dlug_w_milionach)
gen ape_dyn = 100*abs(err_dyn/dlug_w_milionach)

sum ape_one if kwartal >= tq(2024q4)
sum ape_dyn if kwartal >= tq(2024q4)

	/* Model ekstrapolacyjny - liniowy Holta */

tssmooth hwinters holt_fit = dlug_w_milionach, parms(0.5 0.5) iterate(100)

tsline dlug_w_milionach arima011_y1 arima011_ydyn1 holt_fit if kwartal > tq(2023q1), xline(259)

gen err_holt = dlug_w_milionach - holt_fit
gen ae_holt = abs(err_holt)
gen se_holt = err_holt^2
gen ape_holt = 100*abs(err_holt/dlug_w_milionach)

sum ae_holt if kwartal >= tq(2024q4)
sum se_holt if kwartal >= tq(2024q4)
display sqrt(r(mean))
sum ape_holt if kwartal >= tq(2024q4)






		 
