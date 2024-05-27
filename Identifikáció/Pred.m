% LSTM modell kiértékelése a tesztelési adatokon
angle=rand*2*pi-pi;
initcond=[angle,0,angle,0];
angle=angle*180/pi;
Y_test=simulate_once(initcond);
Y_test=Y_test';
S=size(Y_test,1);
Y_pred=zeros(S,4);
netLSTM=resetState(netLSTM);
Y_pred(1,:)=initcond;
    for t=2:S
        [Y_pred(t,:),state]=predict(netLSTM,Y_pred(t-1,:));
        netLSTM.State=state;
    
    end
Y_pred=Y_pred';
Y_test=Y_test';


L_1 = 1;
L_2 = 1.5;
m_1 = 2;
m_2 = 1;
g = 9.8;

for i = 1:size(Y_pred, 2)
   x_11 = L_1 * sin(Y_test(3, i));
    y_11 = -L_1 * cos(Y_test(3, i));
    x_21 = L_1 * sin(Y_test(3, i)) + L_2 * sin(Y_test(1, i));
    y_21 = -L_1 * cos(Y_test(3, i)) - L_2 * cos(Y_test(1, i));


    x_12 = L_1 * sin(Y_pred(3, i));
    y_12 = -L_1 * cos(Y_pred(3, i));
    x_22 = L_1 * sin(Y_pred(3, i)) + L_2 * sin(Y_pred(1, i));
    y_22 = -L_1 * cos(Y_pred(3, i)) - L_2 * cos(Y_pred(1, i));
    
    plot(x_11, y_11, 'ro', 'MarkerSize', m_1*10, 'MarkerFaceColor', 'r');
    hold on;
    plot([0, x_11], [0, y_11], 'r-');
    plot(x_21, y_21, 'go', 'MarkerSize', m_2*10, 'MarkerFaceColor', 'r');
    plot([x_11, x_21], [y_11, y_21], 'r');
 
    plot(x_12, y_12, 'ro', 'MarkerSize', m_1*10, 'MarkerFaceColor',  [0.5 0 0.5]);
    hold on;
    plot([0, x_12], [0, y_12], 'Color', [0.5 0 0.5]);
    plot(x_22, y_22, 'go', 'MarkerSize', m_2*10, 'MarkerFaceColor',  [0.5 0 0.5]);
    plot([x_12, x_22], [y_12, y_22], 'Color', [0.5 0 0.5]);

    axis equal;
   
    center_x = 0;
    center_y = 0; 
   
    axis([center_x - 3, center_x + 3, center_y - 3, center_y + 3]); 
    hold off;
    drawnow; 
    pause(0.5); 
    end


