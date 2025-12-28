clearvars; close all; clc;

p1 = 2;
p2 = 1;
p3 = 1;
p4 = 0.5;
p5 = 1;

A = [p1+p2+p4,-p2,0;-p2,p2+p3,-p3;0,-p3,p3+p5];

Cmat = eye(3);
bvec = [p1;0;0];

freqList = [1 8 20];

for m = 1:numel(freqList)

    w = freqList(m);
    Tmax = max(5, 10/w);
    NN = 10000;
    dt = Tmax/(NN-1);
    ts = linspace(0, Tmax, NN);

    inp = cos(2*pi*w*ts);
    sol = zeros(3, NN);

    Msys = Cmat + dt*A;

    for n = 2:NN
        sol(:,n) = Msys \ (Cmat*sol(:,n-1) + bvec*dt*inp(n));
    end

    figure('Color','w');
    plot(ts, sol(3,:), 'LineWidth', 1.4);
    xlabel('Time (s)');
    ylabel('V_3 (V)');
    title(['Node 3 Output for f = ', num2str(w), ' Hz']);
    grid on;

    T0 = 1/w;
    idx = ts >= (Tmax - 3*T0);
    seg = sol(3, idx);
    amp = 0.5*(max(seg) - min(seg));

    fprintf('Frequency %d Hz → steady-state amplitude = %.6e V\n', w, amp);
end
