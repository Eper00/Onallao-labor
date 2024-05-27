% LSTM modell kiértékelése a tesztelési adatokon
function [Y_test,Y_pred]=Pred(finalstate,netLSTM)
initcond=finalstate;
Y_test=Simulate_once(initcond);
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
end

