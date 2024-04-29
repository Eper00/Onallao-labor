angle_tests=rand(1,50)*2*pi-pi;
pred_errors=zeros(1,50);

for i=1:50
    initconds=[angle_tests(i),0,angle_tests(i),0];
    Y_test=simulate_once(initconds);
 
   
    Y_test=Y_test';
    S=size(Y_test,1);
    Y_pred=zeros(S,4);
    Y_pred(1,:)=initconds;
    netLSTM=resetState(netLSTM);
    for t=2:S
        [Y_pred(t,:),state]=predict(netLSTM,Y_pred(t-1,:));
        netLSTM.State=state;
        pred_errors(i)=pred_errors(i)+(Y_pred(t,1)-Y_test(t,1)+Y_pred(t,3)-Y_test(t,3))^2;
    end
end
angle_tests=angle_tests*(180/pi);
hold on;
plot(angle_tests,pred_errors,'o');
grid on;
xlabel("Kiinduló helyzetek");
ylabel("A hiba az egyes kiinduló helyzetkhez");
plot(angles,0);
legend("Teszt pontok hibái","Tanító pontok");