
testpoints=50;
angle_tests=rand(2,testpoints)*2*pi-pi;
pred_errors=zeros(1,testpoints);

for i=1:testpoints
    initconds=[angle_tests(1,i),0,angle_tests(2,i),0];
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
plot3(angle_tests(1,:),angle_tests(2,:),pred_errors,'o');
hold on;
grid on;
xlabel("A kötött inga kezdő szöge [°]");
ylabel("A nem kötött inga kezdő szöge [°]");
zlabel("A hiba az egyes kiinduló helyzetkhez");
plot3(angles(1,:),angles(2,:),zeros(1,size(angles,2)),"square");
r=120;
teta=-pi:0.01:pi;
x=r*cos(teta);
y=r*sin(teta);
plot3(x,y,zeros(1,numel(x)),"-");
legend("Teszt pontok hibái","Tanító pontok","120°-os kitérések");