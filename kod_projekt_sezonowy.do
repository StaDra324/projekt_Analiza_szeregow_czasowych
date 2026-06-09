*** KOD DO PROJEKTU ZALICZENIOWEGO ASC ***

***		        SZEREG SEZONOWY 	   ***

*========================================*

clear all

/* ustawienie katalogu roboczego z danymi */
cd "C:\Users\stas\Desktop\Moje foldery\STUDIA\3_rok\ASC\projekt\dane" 

/* import danych */
import delimited temperatury.csv 

/* opis zawartosci pliku */
describe 

/* obejrzenie formatu vertical (docelowo ma być data)*/
list vertical in 1/5


/* STWORZENIE ZMIENNEJ CZASOWEJ */

	/* zmiana stringa na datę */
gen data = date(vertical, "DMY")
format data %td

	/* wyciągnięcie miesięcy */
gen miesiac = mofd(data)
format miesiac %tm

	/* ustawienie wymiaru czasowego */
tsset miesiac
tsline avg_temp

	/* usunięcie niepotrzebnych zmiennych */
drop vertical
drop data

/* TESTOWANIE STACJONARNOŚCI */

	/* Oryginalna zmienna */
	
	/* test DF z trendem*/
dfuller avg_temp, nocons reg  

	/* regresja ręcznie */
reg d.avg_temp l.avg_temp, nocons

	/* test BG */
bgodfrey, lags(1/4) 
		/* odrzucamy H0, więc trzeba użyć ADF */
		
		/* test ADF */
dfuller avg_temp, nocons reg lags(12)

	/* regresja ręcznie */
reg d.avg_temp l.avg_temp d.l.avg_temp d.l2.avg_temp d.l3.avg_temp d.l4.avg_temp d.l5.avg_temp d.l6.avg_temp d.l7.avg_temp d.l8.avg_temp d.l9.avg_temp d.l10.avg_temp d.l11.avg_temp d.l12.avg_temp, nocons

	/* test BG */
bgodfrey, lags(1/4)

	/* test KPSS */
kpss avg_temp, notrend

	/* przy 12 rozszerzeniach BG przechodzi. ADF wskazuje na niesta-
	     cjonarność, podobnie jak KPSS, więc trzeba zbadać stopień
		 zintegrowania*/
		
	/* Zmienna zróżnicowana jednokrotnie */
	
	/* wygenerowanie zmiennej zróżnicowanej */
gen d_avg_temp=d.avg_temp
tsline d_avg_temp

	/* test DF*/
dfuller d_avg_temp, nocons reg

	/* regresja ręcznie, badamy zróżnicowaną więc regresja
	     podwójnie zróżnicowanej na jednokrotnie zróżnico-
		 wanej opóźnionej */
reg d.d_avg_temp d.l.avg_temp, nocons

	/* test BG */
bgodfrey, lags(1/4) 
		/* odrzucamy H0, trzeba użyć ADF */
		
		/* test ADF */
dfuller d_avg_temp, nocons reg lags(12)

	/* regresja ręcznie */
reg d.d.avg_temp d.l.avg_temp d.d.l.avg_temp d.d.l2.avg_temp d.d.l3.avg_temp d.d.l4.avg_temp d.d.l5.avg_temp d.d.l6.avg_temp d.d.l7.avg_temp d.d.l8.avg_temp d.d.l9.avg_temp d.d.l10.avg_temp d.d.l11.avg_temp d.d.l12.avg_temp, nocons

	/* test BG */
bgodfrey, lags(1/4)

	/* test KPSS */
kpss d_avg_temp, notrend
		
	/* przy 12 rozszerzeniach BG przechodzi. ADF wskazuje na sta-
	     cjonarność, podobnie jak KPSS */		
		 
	/* zatem na podstawie analizy stacjonarności zawyroko-
	     wać można, że zmienna jest niestacjonarna, zinte-
		 growana w stopniu 1 */	

/* SPRAWDZENIE CZY ZMIENNA JEST BIAŁYM SZUMEM */			 
		 
	/* test Ljunga-Boxa */	
wntestq avg_temp
wntestq d_avg_temp 
		 
		/* żaden z szeregów nie jest białym szumem */

/* MODEL SARIMA */

	/* wygenerowanie różnicy sezonowej zmiennej zróżnicowanej*/
gen s_d_avg_temp=s12.d_avg_temp 
tsline s_d_avg_temp

/* wykres ACF */
ac s_d_avg_temp, name (acf_s_d_avg_temp) 

/* wykres PACF */
pac s_d_avg_temp, name (pacf_s_d_avg_temp) 

/* jednoczesne wyświetlenie wykresów */
graph combine acf_s_d_avg_temp pacf_s_d_avg_temp 
		 
		 
		 
arima avg_temp, arima(2,1,1) sarima(2,1,1,12)		 		 
estat ic /*kryteria informacyjne*/
estimates store arima211sar211 /*zapisanie wynikow kryteriow informacyjnych*/

arima avg_temp, arima(1,1,1) sarima(2,1,1,12)		 		 
estat ic /*kryteria informacyjne*/
estimates store arima111sar211 /*zapisanie wynikow kryteriow informacyjnych*/

arima avg_temp, arima(0,1,1) sarima(2,1,1,12)		 		 
estat ic /*kryteria informacyjne*/
estimates store arima011sar211 /*zapisanie wynikow kryteriow informacyjnych*/

arima avg_temp, arima(0,1,1) sarima(0,1,1,12)		 		 
estat ic /*kryteria informacyjne*/
estimates store arima011sar011 /*zapisanie wynikow kryteriow informacyjnych*/

arima avg_temp, arima(0,1,0) sarima(0,1,1,12)		 		 
estat ic /*kryteria informacyjne*/
estimates store arima010sar011 /*zapisanie wynikow kryteriow informacyjnych*/

arima avg_temp, arima(0,1,0) sarima(0,1,0,12)		 		 
estat ic /*kryteria informacyjne*/
estimates store arima010sar010 /*zapisanie wynikow kryteriow informacyjnych*/
		 
arima avg_temp, arima(1,1,0) sarima(0,1,1,12)		 		 
estat ic /*kryteria informacyjne*/
estimates store arima110sar011 /*zapisanie wynikow kryteriow informacyjnych*/		 

arima avg_temp, arima(1,1,1) sarima(0,1,1,12)
estat ic
estimates store arima111sar011

arima avg_temp, arima(2,1,0) sarima(0,1,1,12)
estat ic
estimates store arima210sar011

arima avg_temp, arima(0,1,1) sarima(1,1,0,12)
estat ic
estimates store arima011sar110

arima avg_temp, arima(1,1,0) sarima(1,1,0,12)
estat ic
estimates store arima110sar110

arima avg_temp, arima(1,1,1) sarima(1,1,1,12)
estat ic
estimates store arima111sar111
		 
/* porównanie kryteriów informacyjnych */
estimates stats arima211sar211 arima111sar211 arima011sar211 arima011sar011 arima010sar011 arima010sar010 arima110sar011 arima111sar011 arima210sar011 arima011sar110 arima110sar110  arima111sar111


arima avg_temp, arima(0,1,1) sarima(0,1,1,12)

predict e011011, residuals
wntestq e011011

predict sarima011011_dyn, y dynamic(tm(2025m1))

tsline avg_temp sarima011011_dyn if miesiac > tm(2024m1), xline(780)

tssmooth shwinters hw_add = avg_temp, parms (0.5 0.5 0.5) iterate (100)

tsline avg_temp sarima011011_dyn hw_add if miesiac > tm(2024m1), xline(780)

	/* błędy prognozy dynamicznej SARIMA */
gen err_sarima_dyn = avg_temp - sarima011011_dyn
gen ae_sarima_dyn = abs(err_sarima_dyn)
gen se_sarima_dyn = err_sarima_dyn^2
gen ape_sarima_dyn = 100*abs(err_sarima_dyn/avg_temp)

	/* błędy modelu Holta-Wintersa */
gen err_hw_add = avg_temp - hw_add
gen ae_hw_add = abs(err_hw_add)
gen se_hw_add = err_hw_add^2
gen ape_hw_add = 100*abs(err_hw_add/avg_temp)

	/* MAE */
sum ae_sarima_dyn if miesiac >= tm(2025m1)
sum ae_hw_add if miesiac >= tm(2025m1)

	/* RMSE */
sum se_sarima_dyn if miesiac >= tm(2025m1)
display sqrt(r(mean))

sum se_hw_add if miesiac >= tm(2025m1)
display sqrt(r(mean))


