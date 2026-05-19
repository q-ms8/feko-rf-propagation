close ALL;
%%
snr_db=0:1:20;
snr= 10.^(snr/10);
n=64; %simples
n_interations=10^3;
m=4; % modulation order
nb=log2(m);
QPSKMOD= comm.PSKModulator(m,'BitInput',true,'PhaseOffset',pi/m);
QPSKDem= comm.PSKDemodulator(m,'BitOutput',true,'PhaseOffset',pi/m);

for n=1:length(snr_db)
    for k=1:n_interations
        d=round(rand(n*nb,1));
        x=step(QPSKMOD,d);
        h= 1/sqrt(2)*(rand(1,length(x))+1i*randn(1,length(x))); %flat rayleigh
        xf=(abs(h')).*x;
        %% AWGN channel
        y=awgn(x,snr_db(n),'measured');
        y_est=step(QPSKDem,y);
        %% FADING channel
        y_fading=awgn(xf,snr_db(n),'measured');
        y_est_fading=step(QPSKDem,y_fading);
        %% BER calculation
        error(k)=sum(y_est~=d);
        error_fading(k)=sum(y_est_fading~=d);
    end
    BER(n)=mean(error)/(n*nb);
    BER_fading(n)=mean(error_fading)/(n*nb);
end
%% Pe calculation based on theory formula
Pe=qfunc(sqrt(snr));
pe_fading=0.5*(1-sqrt(snr./(2+snr)));


figure
semilogy(snr_db,BER,'ok','LineWidth',1.5)
hold on
semilogy(snr_db,pe,'--r','LineWidth',1.5)
semilogy(snr_db,BER_fading,'ob','LineWidth',1.5)
semilogy(snr_db,pe_fading,'--m','LineWidth',1.5)
xlabel('SNR[dB]')
ylabel('BER')
title('QPSK Performence over AWGN and fading channel')
axis([0 25 10^(-4) 1])
legend('AWGN channel','AWGN channel theory','fading channel','fading channel theory')
grid


