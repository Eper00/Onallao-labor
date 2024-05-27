% Adatok betöltése
clear;
close all;

initpoints=50;
X_train=cell(initpoints,1);
Y_train=cell(initpoints,1);
angles=zeros(2,initpoints);


for i =1:initpoints
angle1=rand*4*pi-2*pi;
angle2=rand*4*pi-2*pi;
angles(1,i)=angle1;
angles(2,i)=angle2;
init=[angle1,0,angle2,0];

data=simulate_once(init)';

X_train{i}=data(1:end-1,:);
Y_train{i}=data(2:end,:);

end
angles=angles*180/pi;

% Az állapotok eltolva egy időegységgel

% LSTM modell létrehozása
input_size = size(X_train{1}, 2); % Az állapotvektor mérete
num_hidden_units = 250; % Rejtett egységek száma
output_size = size(X_train{1}, 2); % Az oszlopvektor mérete megegyezik az állapotvektor méretével
layers = [ 
    sequenceInputLayer(input_size)
    lstmLayer(num_hidden_units)
    fullyConnectedLayer(output_size)];






% Tanítási beállítások
options = trainingOptions("adam", ...
    MaxEpochs=100, ...
    MiniBatchSize=10,...
    Verbose=false);


% LSTM modell tanítása


netLSTM = trainnet(X_train, Y_train, layers,"mse",options);


