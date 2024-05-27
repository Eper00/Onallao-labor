clearvars;
clear;
clc;




% Kezdeti paraméterek
Kp_initialparam=10;
Ki_initialparam=10;
Kd_initialparam=10;
reference=pi/8;
training_points=zeros(50,1);
% Meghatározzuk a tanító pontokat
for k=1:50
    training_points(k)=(k)*pi/180;
end
initial_params = [Kp_initialparam, Ki_initialparam, Kd_initialparam];
% Korlátozások
lb = [0, 0, 0]; % alsó korlátok
ub = [200, 200, 200]; % felső korlátok
% Négyzetes hiba minimalizálása fmincon segítségével
optimal_params = fmincon(@(params) cost(params(1), params(2), params(3),training_points,reference), initial_params, [], [], [], [], lb, ub, []);
clear pid_system;
% Optimalizált paraméterek
optimal_Kp = optimal_params(1);
optimal_Ki = optimal_params(2);
optimal_Kd = optimal_params(3);

ref=ones(100,1)*reference;

firsttheta=zeros(100,50);
%firstx=zeros(100,50);
firstu=zeros(100,50);

finalltheta=zeros(100,50);
%finallx=zeros(100,50);
finallu=zeros(100,50);


for k =1:50
   
    [firsttheta(:,k),firstx(:,k),firstu(:,k)]=simulate(initial_params(1),initial_params(2),initial_params(3),k*pi/120,reference);
    [finalltheta(:,k),finallx(:,k),finallu(:,k)]=simulate(optimal_params(1),optimal_params(2),optimal_params(3),k*pi/120,reference);
end

drawangle(firsttheta,reference);
draw(firstu);
draw(firstx);

drawangle(finalltheta,reference);
draw(finallu);
draw(finallx);

function drawangle(points,ref)
   figure;
  
    REF=ones(100,1)*ref;
    X=1:100;
    Y=ones(100,1);
    for k=1:50
        grid on;
        plot3(X,Y,points(:,k),'o-','LineWidth',2);
        plot3(X,Y,REF,'-','LineWidth',1);
        hold on;
        Y=Y+10;
    end
    hold off;
end

function draw(points)
   figure;
  
    X=1:100;
    Y=ones(100,1);
    for k=1:50
        grid on;
        plot3(X,Y,points(:,k),'o-','LineWidth',2);
        hold on;
        Y=Y+10;
    end
    hold off;
end


function ISE=cost(Kp,Ki,Kd,i,ref)
  ISE=0;
  res=zeros(100,1);
  out=zeros(100,1);
  REG=1;
  toggle=0;
  
  for oneparamater=1:50
  [res,~,u]=simulate(Kp,Ki,Kd,i(oneparamater),ref);
  
         for onesimulation=1:100
               if toggle==1 && res(onesimulation)>ref*1.1
                  REG=REG+10;
               else
                  REG=REG-1;
                end
                if toggle==0 && res(onesimulation)<ref*0.9
                   REG=REG+10;
                else
                    REG=REG-1;
                end

                if res(onesimulation)>pi/2 || res(onesimulation)<-pi/2
                    REG=REG+5;
                else
                    REG=REG-1;
                end
                   
                
                if u(onesimulation)>25 || u(onesimulation)<-25
                    REG=REG+100;
                else
                    REG=REG-1;
                end
                ISE=ISE+(ref-res(onesimulation))^2+REG;
         end
  end
end

function [restheta,resx,u]=simulate(Kp_Param,Ki_Param,Kd_param,i,reference)
u=zeros(100,1);
u(1)=0;
restheta = zeros(100, 1);
resx=zeros(100,1);
restheta(1) = i;
    for k = 2:100
        err = reference - restheta(k-1); 
        [outheta,outx,u(k)] = pid_system(err, Kp_Param, Ki_Param, Kd_param,restheta(k-1),k);
        resx(k)=resx(k-1)+outx;
        restheta(k) = restheta(k-1) +  outheta;
    end

end

% Ez a függvény felelős a PID és a szakasz dinamikájáért
% Bemenet : A PID paraméterei, a hiba jel, és akezdeti állapot
% Kimenet : A PID válasza és a gerjetés értékei

function [outputheta,outputx, u] = pid_system(error, Kp, Ki,Kd,ctheta,call_count)
    persistent integral_term
    persistent prev_error
    dt = 0.01;
    if isempty(integral_term)
        integral_term = 0;

    end
    if isempty(prev_error)
        prev_error = 0;
    end



    % PID vezérlő kimenete
    proportional_term = Kp * error;
    integral_term = integral_term + Ki * error;
    derivative_term = Kd * (error - prev_error);
    u = (proportional_term + integral_term + derivative_term);
    % Frissítés az előző hiba értékével
  
    prev_error = error;
 

    
    
    [outputheta,outputx]=plant(u,dt,ctheta);
    if call_count==100
      integral_term=0;
      prev_error=0;
    end
end
%Numerikus integrálása a gyursulásnak hogy megkapjam a helyet
% Bemenet az erő a kocsira 
% Kimenet a theta elemi elmozdulás

function [outt,outx]=plant(u,dt,ctheta)
    persistent M;
    persistent m;
    persistent l;
    persistent g;
    M=0.1;
    m=0.005;
    l=0.5;
    g=9.81;


       
    outt=(g*sin(ctheta)-m/(m+M)*l*(ctheta/dt)^2*sin(ctheta)*cos(ctheta)+u/(m+M)*cos(ctheta))*1/((l-m/(m+M))*cos(ctheta))*dt^2;
    outx=((l*outt)*cos(ctheta)-(g*sin(ctheta)/cos(ctheta)))*dt^2;
end
