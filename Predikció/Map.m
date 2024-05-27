clear;
close all;
init=[-2*pi/3,0,-2*pi/3,0];
[net,final]=Collect_and_train(init);
[Ytest,Ypred]=Pred(final,net);

t=size(Ytest,2);
Ytest(1,:)=Ytest(1,:)*180/pi;
Ytest(3,:)=Ytest(3,:)*180/pi;
Ypred(1,:)=Ypred(1,:)*180/pi;
Ypred(3,:)=Ypred(3,:)*180/pi;

subplot(2,2,1);
hold on;
grid on;
plot(1:t,Ytest(1,:),'r');
plot(1:t,Ypred(1,:),'b');
ylabel("Az inga kitérése [°]");
xlabel("Az idő");
s=num2str(init*180/pi);
title(s," kötött inga");
hold off;

subplot(2,2,2);
hold on;
grid on;
plot(1:t,Ytest(3,:),'r');
plot(1:t,Ypred(3,:),'b');
ylabel("Az inga kitérése [°]");
xlabel("Az idő");
title(s,"nem kötött inga");
Ytest(1,:)=Ytest(1,:)*pi/180;
Ytest(3,:)=Ytest(3,:)*pi/180;
Ypred(1,:)=Ypred(1,:)*pi/180;
Ypred(3,:)=Ypred(3,:)*pi/180;
subplot(2,2,3);
Visu(Ytest,Ypred);
