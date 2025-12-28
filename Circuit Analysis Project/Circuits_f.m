clear; close all; clc;

% circuit matrices (same as before)
gR1 = 1/0.5; gR2 = 1; gR3 = 1; gR4 = 1/2; gR5 = 1;
G = [ gR1+gR2+gR4, -gR2, 0; -gR2, gR2+gR3, -gR3; 0, -gR3, gR3+gR5 ];
C = eye(3);
B = [gR1;0;0];

T = 20;                      % simulation end time
N_list = [500 1000 2000 5000 10000 20000];
N_ref = 100000;              % high-res reference (increase if you can)

% compute reference solution (V3_ref)
dt_ref = T/(N_ref-1);
t_ref = linspace(0,T,N_ref);
Vin_ref = ones(1,N_ref);
Vref = zeros(3,N_ref);
A_ref = C + G*dt_ref;
for i=2:N_ref
    Vref(:,i) = A_ref \ (C*Vref(:,i-1) + B*(dt_ref*Vin_ref(i)));
end
V3_ref = Vref(3,:);

% preallocate
results = zeros(numel(N_list),4); % N, dt, RMSE, maxErr, ssErr
colors = lines(numel(N_list));

figure('Color','w'); hold on;
figure('Color','w'); hold on; % zoomed

for idx = 1:numel(N_list)
    N = N_list(idx);
    dt = T/(N-1);
    t = linspace(0,T,N);
    Vin = ones(1,N);
    V = zeros(3,N);
    A = C + G*dt;
    for k = 2:N
        V(:,k) = A \ (C*V(:,k-1) + B*(dt*Vin(k)));
    end
    V3 = V(3,:);
    % interpolate reference to current time grid to compute errors
    V3_ref_interp = interp1(t_ref, V3_ref, t, 'linear');
    rmse = sqrt(mean((V3 - V3_ref_interp).^2));
    maxe = max(abs(V3 - V3_ref_interp));
    sserr = abs(V3(end) - V3_ref_interp(end));
    results(idx,:) = [N, dt, rmse, maxe];
    % plotting overlays
    figure(1); plot(t, V3, 'LineWidth', 1.1, 'Color', colors(idx,:), 'DisplayName', sprintf('N=%d',N)); hold on;
    figure(2); idx_zoom = t <= 2; plot(t(idx_zoom), V3(idx_zoom), 'LineWidth', 1.1, 'Color', colors(idx,:), 'DisplayName', sprintf('N=%d',N)); hold on;
end

figure(1);
xlabel('Time (s)'); ylabel('V_3 (V)');
title('V_3(t) — different N'); legend('show'); grid on;

figure(2);
xlabel('Time (s)'); ylabel('V_3 (V)');
title('V_3(t) zoom 0–2 s'); legend('show'); grid on;

% error vs dt (log-log)
dt_vals = results(:,2);
rmse_vals = results(:,3);
maxe_vals = results(:,4);

figure('Color','w');
loglog(dt_vals, rmse_vals, '-o','LineWidth',1.4); hold on;
loglog(dt_vals, maxe_vals, '-s','LineWidth',1.4);
xlabel('dt (s)'); ylabel('Error (V)');
legend('RMSE','Max abs error','Location','best');
title('Error vs dt (log-log)');
grid on;

% show numeric table
TBL = table(results(:,1), results(:,2), results(:,3), results(:,4), ...
    'VariableNames', {'N','dt','RMSE','MaxError'});
disp(TBL);
