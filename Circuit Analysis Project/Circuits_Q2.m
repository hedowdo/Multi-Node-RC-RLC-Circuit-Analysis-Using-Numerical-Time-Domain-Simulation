clearvars; close all; clc;

a1 = 2;
a2 = 1;
a3 = 1;
a4 = 0.5;
a5 = 1;

M = [a1+a2+a4, -a2,       0;
     -a2,      a2+a3,  -a3;
      0,       -a3,     a3+a5];

Q = eye(3);
D = [a1; 0; 0];

Tmax = 20;
K = 10000;
h = Tmax/(K-1);
tt = linspace(0, Tmax, K);

u = ones(1, K);
X = zeros(3, K);
X(:,1) = [1;1;1];

Z = Q + h*M;

for k = 2:K
    X(:,k) = Z \ (Q*X(:,k-1) + D*h*u(k));
end

dc = M \ D;
fin = X(:,end);

figure('Color','w');
plot(tt, X(1,:), 'LineWidth', 1.4); hold on;
plot(tt, X(2,:), 'LineWidth', 1.4);
plot(tt, X(3,:), 'LineWidth', 1.4);
yline(dc(1), '--');
yline(dc(2), '--');
yline(dc(3), '--');
xlabel('Time (s)');
ylabel('Voltage (V)');
title('Node Responses for Step Input with Initial Voltages');
legend('V1','V2','V3');
grid on;

tcut = tt <= 6;
figure('Color','w');
plot(tt(tcut), X(1,tcut), 'LineWidth', 1.4); hold on;
plot(tt(tcut), X(2,tcut), 'LineWidth', 1.4);
plot(tt(tcut), X(3,tcut), 'LineWidth', 1.4);
xlabel('Time (s)');
ylabel('Voltage');
title('First 6 Seconds – Step Response');
legend('V1','V2','V3');
grid on;

figure('Color','w');
plot(tt, X(3,:), 'LineWidth', 1.6); hold on;
yline(dc(3), '--r');
xlabel('Time (s)');
ylabel('V3 (V)');
title('Node 3 Voltage');
grid on;

fprintf('\nInitial Conditions: [%g %g %g]\n', X(1,1), X(2,1), X(3,1));
fprintf('Final numeric: %.9f  %.9f  %.9f\n', fin(1), fin(2), fin(3));
fprintf('DC solution:  %.9f  %.9f  %.9f\n\n', dc(1), dc(2), dc(3));
