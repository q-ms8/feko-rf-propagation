CLOSE ALL ; CLC ; CLEAR ;
%%
SNR_DB= 0:1:20;
SNR= 10.^(SNR_DB/10) ;
N= 64 ;
N_iterations= 10^3 ;
m= 4 ;
nb= log2(m) ;
QpskMod= comm.pskModulator(m,'bitInput',true,'phaseoffset',pi/m) ;
QpskDem= comm.pskDemodulator(m,'bitOutpt',true,'phaseoffset',pi/m) ;

for n= 1:length(snr_db) 
   
   for k= N_iterations
       d=round(rand(N*Nb,1)) ;
       x=step(QpskMod,d) ;
       h=1/Step(2)*(randn(1,length(x))+1i*randn(1,length(x))) ;
       xf=(abs(h')),*x; 
       %% AWGN channe1 
       y=awgn(x,SNR_DB(n),'mesured') ;
       y_set=step(QpskDem,y) ;
       %% EADING channe1
       y_fading=awgn(xf,SNR_DB(n),'mesured') ;
       y_est_fading=step(QpskDem,y_fading) ;
       %% BER calculation 
       error(k)=sum(y_est~=d) ;
       error_fading(k)=sum(y_est_fading~=d) ;
   end

       BER(n)=mean(error)/(N*nb) ;
       BER_fading(n)=mean(error_fading)/(N*nb) ;
end
%% Pe calculation based on theory formula
Pe=qfunc(sqrt(SNR)) ;
Pe_fadind(n)=0.5*(1-sqrt(SNR./(2+SNR))) ;


figure
semilogy(SNR_DB,BER,'ok','linewidth',1.5)
hold on 
semilogy(SNR_DB,Pe,'--r','linewidth',1.5)
semilogy(SNR_DB,BER_fading,'ob','linewidth',1.5)
semilogy(SNR_DB,Pe_fadind,'--m','linewidth',1.5)
xlabel('SNR[dB]')
ylabel('BER')
title('QPSK Performence over AWGN and fading channel')
axis([0 25 10^(-4) 1])
legend('AWGN channel','AWGN channel theory','fading channel','fading channel theory')
grid







