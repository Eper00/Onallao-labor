% Adatok betöltése
function [netLSTM,finalstate] =Collect_and_train(init)
data=Simulate_once(init);

X_train=data(:,1:end-1);
Y_train=data(:,2:end);

num_hidden_units=250;
section_depth=2;
mini_batch_size=100;

X_val=X_train(:,floor(0.9*end):end)';
Y_val=Y_train(:,floor(0.9*end):end)';
X_train=X_train(:,1:floor(0.9*end))';
Y_train=Y_train(:,1:floor(0.9*end))';


input_size = size(X_train, 2); 
output_size = size(X_train, 2); 

layers = sequenceInputLayer(input_size);
for i = 1:section_depth
    layers = [layers;lstmLayer(num_hidden_units,OutputMode="sequence",InputWeightsInitializer="glorot")];
end

layers = [ 
    layers
    fullyConnectedLayer(output_size,WeightsInitializer="glorot")];

% Tanítási beállítások
options = trainingOptions("adam", ...
    InitialLearnRate=0.01,...
    MaxEpochs=100, ...
    MiniBatchSize=mini_batch_size,...
    Verbose=false, ...
    Plots="training-progress");

netLSTM = trainnet(X_train,Y_train,layers,"mse",options);
finalstate=data(:,end);





