clearvars; close all; clc;

g1 = 2;      
g2 = 1;
g3 = 1;
g4 = 0.5;
g5 = 1;

Gm = [g1+g2+g4,-g2,0;-g2,g2+g3,-g3;0,-g3,g3+g5];

Cm = eye(3);

Bu = [g1; 0; 0];

tEnd = 30;
pts = 10000;
dt = tEnd/(pts-1);
T = linspace(0, tEnd, pts);

u = ones(1, pts);

V = zeros(3, pts);

M = Cm + dt*Gm;

for k = 2:pts
    V(:,k) = M \ (Cm*V(:,k-1) + Bu*dt*u(k));
end

figure;
plot(T, V(1,:), T, V(2,:), T, V(3,:), 'LineWidth',1.3);
xlabel('Time (s)');
ylabel('Voltage (V)');
title('Node Voltages for Step Input');
legend('V1','V2','V3');
grid on;

ss_num = V(:,end);
fprintf('Numerical steady state: %.9f  %.9f  %.9f\n', ss_num(1), ss_num(2), ss_num(3));

ss_dc = Gm \ Bu;
fprintf('DC solution: %.9f  %.9f  %.9f\n', ss_dc(1), ss_dc(2), ss_dc(3));
