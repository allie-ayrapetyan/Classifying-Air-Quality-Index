
ODS RTF File="F:\STAT550\finalprelim.rtf";  
ODS Listing Close;	
ODS graphics on;

data ozoneT2; set ozoneT;
If oz_1h >=0 & oz_1h <= 59 then AQI='Good';
If oz_1h >=60 & oz_1h <= 75 then AQI='Moderate       ';
If oz_1h >=76 & oz_1h <= 95 then AQI='UnSG           ';
If oz_1h >=96 & oz_1h <= 115 then AQI='Unhealthy        ';
If oz_1h >=116 & oz_1h <=374 then AQI='VeryUn          ';
If oz_1h >=375 then AQI='Hazardous';
If Season2='Summer' then SeasonC=1 ;
If Season2='Winter' then SeasonC=0 ;
run;


/*********Relabeling Validation Set**************/
data ozoneV2; set ozoneV;
If oz_1h >=0 & oz_1h <= 59 then AQI='Good';
If oz_1h >=60 & oz_1h <= 75 then AQI='Moderate       ';
If oz_1h >=76 & oz_1h <= 95 then AQI='UnSG           ';
If oz_1h >=96 & oz_1h <= 115 then AQI='Unhealthy        ';
If oz_1h >=116 & oz_1h <=374 then AQI='VeryUn          ';
If oz_1h >=375 then AQI='Hazardous';
If Season2='Summer' then SeasonC=1 ;
If Season2='Winter' then SeasonC=0 ;
run;

/*******Preliminary Analysis******************/
Title 'Ozone Measurements By Date';
proc gplot data=ozoneT2;
 plot oz_1h*date;
 run;
 Title 'Ozone Measurements By Month';
proc gplot data=ozoneT2;
 plot oz_1h*month;
 run;

Title 'Ozone Measurement Differences between Summer and Winter';
proc boxplot data=OzoneT2;
   plot oz_1h*season2;
run;

proc corr data=ozoneT2;
var temp_max--rh_max prec--wind_v;
run;



/*************************Principal Component Analysis*************************/
proc princomp data=ozoneT2 out=PC;
var temp_max--solar rh_max prec--wind_v;
run;
Proc GPlot Data=PC;
 Plot Prin2*Prin1=1 Prin3*Prin1=1 Prin3*Prin2=1/  VAxis=Axis1 HAxis=Axis2 Frame;
 Axis1  Order=(-7.0 To 7.0 By 1.0);
 Axis2  Order=(-7.0 To 7.0 By 1.0);
 Symbol1 C=Black V=Dot I=None PointLabel=("#RowNames");
Run;
proc greplay igout=work.gseg tc=sashelp.templt
             template=l2r2 nofs;
   treplay 1:gplot 2:gplot1 3:gplot2;
run;
quit;
proc univariate data=PC plot normal;
var Prin1-Prin3;
run;




/*********************Discriminant Analysis**************/
/*****Linear DA**********/

 PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.6 "Mode"=.15 "UnSG"=.15 "Unhe"=.05 "Very"=.05;
 RUN;

PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors proportional;
 RUN;
 
 PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.59 "Mode"=.15 "UnSG"=.15 "Unhe"=.05 "Very"=.05;
 RUN;
  
PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.5 "Mode"=.15 "UnSG"=.15 "Unhe"=.1 "Very"=.1;
 RUN;
  PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.59 "Mode"=.24 "UnSG"=.1 "Unhe"=.05 "Very"=.05;
 RUN;
 

PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.58 "Mode"=.25 "UnSG"=.1 "Unhe"=.05 "Very"=.05;
 RUN;
PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.55 "Mode"=.25 "UnSG"=.1 "Unhe"=.05 "Very"=.05;
 RUN;

 PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.5 "Mode"=.2 "UnSG"=.2 "Unhe"=.05 "Very"=.05;
 RUN;
PROC DISCRIM DATA=ozoneT2 MAHALANOBIS;
 CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.4 "Mode"=.3 "UnSG"=.1 "Unhe"=.1 "Very"=.1;
 RUN;



/****************Assessing the Discriminant Rule with Validation Data Set*************/
Proc DISCRIM Data=ozoneT2
             Testdata=ozoneV2 TestOut=PlotP TestOutD=PlotD;
   CLASS AQI;
 VAR prin1 prin2 prin3 seasonC;
 priors "Good"=.6 "Mode"=.15 "UnSG"=.15 "Unhe"=.05 "Very"=.05;
Run;
 



ODS Listing;
ODS RTF Close;
ODS Graphics off;
