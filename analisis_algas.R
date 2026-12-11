#Trabajo de técnicas de modelización

load("~/uni/tecreg/DMwR/data/algae.RData")

summary(algae)

anyNA(algae$season)
anyNA(algae$size)
anyNA(algae$speed)


library(Rcmdr)

scatterplotMatrix(~a1+Chla+Cl+mnO2+mxPH+NH4+NO3+oPO4+PO4, regLine=FALSE, 
                  smooth=FALSE, diagonal=list(method="density"), data=algae)

par(mfrow=c(2,4))
Boxplot( ~ Chla, data=algae, id=list(method="y"))
Boxplot( ~ Cl, data=algae, id=list(method="y"))
Boxplot( ~ mnO2, data=algae, id=list(method="y"))
Boxplot( ~ mxPH, data=algae, id=list(method="y"))
Boxplot( ~ NH4, data=algae, id=list(method="y"))
Boxplot( ~ NO3, data=algae, id=list(method="y"))
Boxplot( ~ oPO4, data=algae, id=list(method="y"))
Boxplot( ~ PO4, data=algae, id=list(method="y"))



par(mfrow=c(1,1))




df<-algae
df[]<-lapply(algae,function(x) ifelse(is.na(x),median(x,na.rm=TRUE),x))
df$season=algae$season
df$size=algae$size
df$speed=algae$speed
#View(df)



####### APARTADO 1 ^^^^^^^^^^^



cor(df[,c("a1","Chla","Cl","mnO2","mxPH","NH4","NO3","oPO4","PO4")], use="complete")[,1]

numSummary(df[,"a1", drop=FALSE], groups=df$season,
           statistics=c("mean", "sd", "IQR", "quantiles"), quantiles=c(0,.25,.5,.75,1))

numSummary(df[,"a1", drop=FALSE], groups=df$size,
           statistics=c("mean", "sd", "IQR", "quantiles"), quantiles=c(0,.25,.5,.75,1))

numSummary(df[,"a1", drop=FALSE], groups=df$speed,
           statistics=c("mean", "sd", "IQR", "quantiles"), quantiles=c(0,.25,.5,.75,1))

####### APARTADO 2 ^^^^^^^^^^^

library(zoo, pos=19)
library(lmtest, pos=19)

Modelo1 <- lm(a1 ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + 
                season + size + speed, data = df)
summary(Modelo1)

####
outlierTest(Modelo1)

resettest(a1 ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + season + 
            size + speed, power=2:3, type="regressor", data=df)
shapiro.test(Modelo1$residuals)

bptest(a1 ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + season + 
         size + speed, varformula = ~ fitted.values(Modelo1), studentize=FALSE, 
       data=df)
####

summary(powerTransform(cbind(a1, Chla, Cl, mnO2, 
                     mxPH, NH4, NO3, oPO4, PO4) ~ 1, data=df, family="yjPower"))

# Viejo sin los quitados
Modelo2 <- lm(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1) + poly(mnO2,degree=2) + poly(mxPH,degree=4) + I((NH4+1)^(-1/5)) +log(NO3+1) +log( oPO4+1) +I((PO4+1)^(1/4))+ season + size + speed, data = df)
summary(Modelo2)


####
outlierTest(Modelo2)

resettest(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1) + I((mnO2+1)^2) + I((mxPH+1)^4) + I((NH4+1)^(-1/5)) +log( 
  NO3+1) +log( oPO4+1) +I((PO4+1)^(1/4))+ season + size + speed, power=2:3, type="regressor", data=df)

shapiro.test(Modelo2$residuals)

bptest(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1) + I((mnO2+1)^2) + I((mxPH+1)^4) + I((NH4+1)^(-1/5)) +log( 
  NO3+1) +log( oPO4+1) +I((PO4+1)^(1/4))+ season + size + speed, varformula = ~ fitted.values(Modelo2), studentize=FALSE, 
       data=df)
####

scatterplotMatrix(~log(a1+1)+ I((Chla+1)^(-1/3)) + log(Cl+1) + I((mnO2+1)^2) + I((mxPH+1)^4) + I((NH4+1)^(-1/5)) +log( 
  NO3+1) +log( oPO4+1) +I((PO4+1)^(1/4)), regLine=FALSE, 
                    smooth=FALSE, diagonal=list(method="density"), data=df)


# La última de hat values para la presentación y la primera de cook para la presentación




df_transformed <- data.frame(
  a1 = log(df$a1 + 1),
  Chla = I((df$Chla+1)^(-1/3)),
  Cl = log(df$Cl + 1),
  mnO2 = I((df$mnO2+1)^2),
  mxPH = I((df$mxPH+1)^4),
  NH4 = I((df$NH4+1)^(-1/5)),
  NO3 = log(df$NO3 + 1),
  oPO4 = log(df$oPO4 + 1),
  PO4 = I((df$PO4+1)^(1/4))
)
#View(df_transformed)

library(corrplot)
corrplot(cor(df_transformed),
         method = "number", tl.col = "black")

vif(Modelo2)
####### APARTADO 3 ^^^^^^^^^^^


library(MASS, pos=18)
Modelo3=stepwise(Modelo2, direction='backward/forward', criterion='AIC')
summary(Modelo3)

vif(Modelo3)

#### Quitando los atípicos
# quitando atípicos a posteriori
## para justificar quitar atípicos
influencePlot(Modelo3, id=list(method="identify", n=2))
par(oldpar)

#influenceIndexPlot(Modelo3, id=list(method="y", n=10), vars=c("Cook", "Studentized", "Bonf", "hat"))

df=df[-c(156,157,116,165,16,28,62,48,148),]


Modelo1.1 <- lm(a1 ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + 
                season + size + speed, data = df)


summary(powerTransform(cbind(a1, Chla, Cl, mnO2, 
                             mxPH, NH4, NO3, oPO4, PO4) ~ 1, data=df, family="yjPower"))

Modelo2.1 <- lm(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1) + poly(mnO2,degree=2) + poly(mxPH,degree=4) + I((NH4+1)^(-1/5)) +I((NO3+1)^(-1/3)) +log( oPO4+1) +I((PO4+1)^(1/5))+ season + size + speed, data = df)



Modelo3.1=stepwise(Modelo2.1, direction='backward/forward', criterion='AIC')
summary(Modelo3.1)

####
outlierTest(Modelo3.1)

resettest(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1)  
          +log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed, power=2:3, type="regressor", data=df)

shapiro.test(Modelo3.1$residuals)

bptest(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1)  
       +log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed, varformula = ~ fitted.values(Modelo3.1), studentize=FALSE, 
  data=df)
####
vif(Modelo3.1)

#Modelo3.2 <- lm(log(a1+1) ~ I((Chla+1)^(-1/3)) + log( oPO4+1) + size, data = df)

plot(allEffects(Modelo3.1))

fitted3.1=fitted(Modelo3.1)
residuals3.1=residuals(Modelo3.1)

plot(fitted3.1,residuals3.1)

encuentradatos=data.frame(Fitted=fitted3.1,Residuals=residuals3.1)

encuentradatos=encuentradatos[encuentradatos$Residuals<0, ]
encuentradatos=encuentradatos[encuentradatos$Fitted<2.2, ]
encuentradatos=encuentradatos[encuentradatos$Residuals<= -encuentradatos$Fitted+0.1, ]
datostocados=rownames(encuentradatos)

datostocados

plot(encuentradatos$Fitted,encuentradatos$Residuals)

dftocado=df[datostocados,]

datostocados=as.numeric(datostocados)

df=df[-datostocados,]

ModeloSus<- lm(a1 ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + 
                 season + size + speed, data = df)

summary(powerTransform(cbind(a1, Chla, Cl, mnO2, 
                             mxPH, NH4, NO3, oPO4, PO4) ~ 1, data=df, family="yjPower"))

ModeloSus2=lm(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1) + I((mnO2+1)^2) + I((mxPH+1)^4) + I((NH4+1)^(-1/5)) + 
        I((NO3+1)^(-1/3)) +log( oPO4+1) +I((PO4+1)^(1/4))+ season + size + speed, data=df)

ModeloSus3=stepwise(ModeloSus2, direction='backward/forward', criterion='AIC')
summary(ModeloSus3)

####
outlierTest(ModeloSus3)

resettest(log(a1+1) ~ I((Chla+1)^(-1/3)) + I((NO3+1)^(-1/3))  
          +log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed, power=2:3, type="regressor", data=df)

shapiro.test(ModeloSus3$residuals)

bptest(log(a1+1) ~ I((Chla+1)^(-1/3)) + I((NO3+1)^(-1/3))  
       +log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed, varformula = ~ fitted.values(ModeloSus3), studentize=FALSE, 
       data=df)
####

table(df$size, df$speed)




####### APARTADO 4 ^^^^^^^^^^^

# Cálculo del ECM para el conjunto de entrenamiento
dftrain=predict(ModeloSus3,df,interval=c("prediction"))
dftrain=exp(dftrain+summary(ModeloSus3)$sigma^2 / 2)-1
sqrt(mean((dftrain[,1]-df$a1)^2))

plot(df$a1,dftrain[,1], xlab="Solución real", ylab="Predicción",xlim = c(0, 140), main="Datos de entrenamiento")

# Cálculo del ECM para el conjunto de validación
load("C:/Users/guill/OneDrive/Escritorio/R-studio/Técnicas de regresion/Datos/DMwR/data/testAlgae.Rdata")

dftest=predict(ModeloSus3,test.algae, interval=c("prediction"))
dftest=na.omit(dftest)
dftest=exp(dftest+summary(ModeloSus3)$sigma^2 / 2)-1

load("C:/Users/guill/OneDrive/Escritorio/R-studio/Técnicas de regresion/Datos/DMwR/data/algaeSols.RData")
dfsols=algae.sols[-c(1,19,23,31,35,36,37,38,39 , 41 , 93,128,130, 133,135,137),]
sqrt(mean((dfsols$a1-dftest[,1])^2))
plot(dfsols$a1,dftest[,1], xlab="Solución real", ylab="Predicción",xlim = c(0, 120), main="Datos de test")








####### APARTADO 5 ^^^^^^^^^^^

corrplot(cor(df[,c("a1","a2","a3","a4","a5","a6","a7")]),
         method = "number", tl.col = "black")



df$at=rowSums(df[,c("a2","a3","a4","a5","a6","a7")])
#View(df)

Modelo5 <- lm(at ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + 
                season + size + speed, data = df)
summary(Modelo5)

####
outlierTest(Modelo5)

resettest(at ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + season + 
            size + speed, power=2:3, type="regressor", data=df)
shapiro.test(Modelo5$residuals)

bptest(at ~ Chla + Cl + mnO2 + mxPH + NH4 + NO3 + oPO4 + PO4 + season + 
         size + speed, varformula = ~ fitted.values(Modelo5), studentize=FALSE, 
       data=df)
####

summary(powerTransform(cbind(at, Chla, Cl, mnO2, 
                             mxPH, NH4, NO3, oPO4, PO4) ~ 1, data=df, family="yjPower"))

Modelo6 <- lm(I((at+1)^0.5) ~ I((Chla+1)^(-1/3)) + log(Cl+1) + I((mnO2+1)^2)
              + I((mxPH+1)^4) + I((NH4+1)^(-1/5)) + I((NO3+1)^(-1/3)) 
              + log( oPO4+1) +I((PO4+1)^(1/4))+ season + size + speed, data = df)
summary(Modelo6)

####
outlierTest(Modelo6)

resettest(I(at+1)^0.5 ~ I((Chla+1)^(-1/3)) + log(Cl+1) + I((mnO2+1)^2) + 
            I((mxPH+1)^4) + I((NH4+1)^(-1/5)) +I((NO3+1)^(-1/3))
          +log( oPO4+1) +I((PO4+1)^(1/4))+ season + 
            size + speed, power=2:3, type="regressor", data=df)

shapiro.test(Modelo6$residuals)

bptest(I(at+1)^0.5 ~ I((Chla+1)^(-1/3)) + log(Cl+1) + I((mnO2+1)^2) + I((mxPH+1)^4) 
       + I((NH4+1)^(-1/5)) +I((NO3+1)^(-1/3))
       +log( oPO4+1) +I((PO4+1)^(1/4))+ season + 
         size + speed, varformula = ~ fitted.values(Modelo6), studentize=FALSE, 
       data=df)
####

Modelo7=stepwise(Modelo6, direction='backward/forward', criterion='AIC')
summary(Modelo7)

####
outlierTest(Modelo7)

resettest(I(at+1)^0.5 ~ log(Cl+1) + I((NH4+1)^(-1/5)) +log( 
  NO3+1) +log( oPO4+1)+ size + speed, power=2:3, type="regressor", data=df)

shapiro.test(Modelo7$residuals)

bptest(I(at+1)^0.5 ~ log(Cl+1) + I((NH4+1)^(-1/5)) +log( 
  NO3+1) +log( oPO4+1)+ size + speed, varformula = ~ fitted.values(Modelo7), studentize=FALSE, 
  data=df)
####

####### APARTADO 6 ^^^^^^^^^^^

Modelo4 <- lm(log(a1+1) ~ I((Chla+1)^(-1/3)) + I((NO3 + 1)^(-1/3))  
+log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed+at, data = df)
summary(Modelo4)
summary(ModeloSus3)

####
outlierTest(Modelo4)

resettest(log(a1+1) ~ I((Chla+1)^(-1/3)) + I((NO3 + 1)^(-1/3))  
          +log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed+at, power=2:3, type="regressor", data=df)

shapiro.test(Modelo4$residuals)

bptest(log(a1+1) ~ I((Chla+1)^(-1/3)) + I((NO3 + 1)^(-1/3))  
       +log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed+at, varformula = ~ fitted.values(Modelo4), studentize=FALSE, 
  data=df)
####

car::linearHypothesis(Modelo4,matrix(c(0,0,0,0,0,0,0,0,0,1),1,10,byrow = TRUE),c(0))

summary(powerTransform(cbind(a1, Chla, NO3, mnO2, 
                             mxPH, NH4, NO3, oPO4, PO4,at) ~ 1, data=df, family="yjPower"))

Modelo4.1 <- lm(log(a1+1) ~ I((Chla+1)^(-1/3)) + log(Cl+1)  
              +log( oPO4+1) +I((PO4+1)^(1/4)) + size + speed+I((at+1)^(1/2)), data = df)

Modelo4.2=stepwise(Modelo4.1, direction='backward/forward', criterion='AIC')
summary(Modelo4.2)
vif(Modelo4.2)


####
outlierTest(Modelo4.2)

resettest(log(a1 + 1) ~ I((Chla + 1)^(-1/3)) + 
            log(oPO4 + 1) + I((PO4 + 1)^(1/4))+ I((NO3 + 1)^(-1/3))
          + size + at, power=2:3, type="regressor", data=df)

shapiro.test(Modelo4.2$residuals)

bptest(log(a1 + 1) ~ I((Chla + 1)^(-1/3)) + 
         log(oPO4 + 1) + I((PO4 + 1)^(1/4))+ I((NO3 + 1)^(-1/3))
       + size + at, varformula = ~ fitted.values(Modelo4.1), studentize=FALSE, 
       data=df)
####


dftrain=predict(Modelo4.2,df,interval=c("prediction"))
dftrain=exp(dftrain+summary(Modelo4.2)$sigma^2 / 2)-1
sqrt(mean((dftrain[,1]-df$a1)^2))

plot(df$a1,dftrain[,1], xlab="Solución real", ylab="Predicción",xlim = c(0, 140), main="Datos de entrenamiento")

# Cálculo del ECM para el conjunto de validación
load("C:/Users/guill/OneDrive/Escritorio/R-studio/Técnicas de regresion/Datos/DMwR/data/testAlgae.Rdata")
load("C:/Users/guill/OneDrive/Escritorio/R-studio/Técnicas de regresion/Datos/DMwR/data/algaeSols.RData")
test.algae$at=rowSums(algae.sols[,c("a2","a3","a4","a5","a6","a7")])
dfsols=algae.sols[-c(1,19,23,31,35,36,37,38,39 , 41 ,93,128,130, 133,135,137),]
dftest=predict(Modelo4.2,test.algae, interval=c("prediction"))
dftest=na.omit(dftest)
dftest=exp(dftest+summary(Modelo4.2)$sigma^2 / 2)-1



sqrt(mean((dfsols$a1-dftest[,1])^2))
plot(dfsols$a1,dftest[,1], xlab="Solución real", ylab="Predicción",xlim = c(0, 120), main="Datos de test")












