% Занятие №2. Проектирование радиопокрытия мобильных сетей

TxPowerBS = 46;
sectors = 3;
TxPowerUE = 24;
AntGainBS = 21;
PenetrationM = 15;
IM = 1;
f_GHz = 1.8;
f_MHz = 1800;
BW_UL = 10e6;
BW_DL = 20e6;
NF_BS = 2.4;
NF_UE = 6;
SINR_DL = 2;
SINR_UL = 4;
MIMOGain = 3;
FeederLoss = 2 + 0.4 + 0.5;
S_macro = 100;
S_micro = 4;

% Задание 1 Расчет бюджета восходящего канала (UL) и MAPL_UL
ThermalNoise_UL = -174 + 10 * log10(BW_UL);
RxSensBS = NF_BS + ThermalNoise_UL + SINR_UL;
MAPL_UL = TxPowerUE - FeederLoss + AntGainBS + MIMOGain - IM - PenetrationM - RxSensBS;

fprintf('1) RxSensBS = %.2f дБм, MAPL_UL = %.2f дБ\n', RxSensBS, MAPL_UL);

% Задание 2 Расчет бюджета нисходящего канала (DL) и MAPL_DL
ThermalNoise_DL = -174 + 10 * log10(BW_DL);
RxSensUE = NF_UE + ThermalNoise_DL + SINR_DL;
MAPL_DL = TxPowerBS - FeederLoss + AntGainBS + MIMOGain - IM - PenetrationM - RxSensUE;

fprintf('2) RxSensUE = %.2f дБм, MAPL_DL = %.2f дБ\n', RxSensUE, MAPL_DL);

% Задание 3 Зависимость потерь сигнала от расстояния
d_m = 1:1:10000;
d_km = d_m / 1000;

% Модель UMiNLOS (микро- и фемтосоты)
PL_umi = 26 * log10(f_GHz) + 22.7 + 36.7 * log10(d_m);

% Модель COST 231 Hata (макросоты, городская застройка U)
hBS = 30;
hms = 1.5;
A = 46.3;
B = 33.9;
a_hms = 3.2 * (log10(11.75 * hms))^2 - 4.97;
Lclutter = 0; 
s_hata = zeros(size(d_km));
s_hata(d_km >= 1) = 44.9 - 6.55 * log10(f_MHz);
s_hata(d_km < 1) = (47.88 + 13.9 * log10(f_MHz) - 13.9 * log10(hBS)) / log10(50);
PL_hata = A + B * log10(f_MHz) - 13.82 * log10(hBS) - a_hms + s_hata .* log10(d_km) + Lclutter;

% Модель Walfish-Ikegami (LOS и NLOS)
dh = 20;
w = 20;
b = 40;
phi = 30;
PL_wi_los = 42.6 + 20 * log10(f_MHz) + 26 * log10(d_km); % прямая видимость (LOS)

L0 = 32.44 + 20 * log10(f_MHz) + 20 * log10(d_km);
L2 = -16.9 - 10 * log10(w) + 10 * log10(f_MHz) + 20 * log10(dh - hms) + (-10 + 0.354 * phi);
L11 = -18 * log10(1 + hBS - dh);
ka = 54;
kd = 18;
kf = -4 + 0.7 * (f_MHz / 925 - 1);
L1 = L11 + ka + kd * log10(d_km) + kf * log10(f_MHz) - 9 * log10(b);
PL_wi_nlos = L0 + max(L1 + L2, 0); % отсутствие прямой видимости (NLOS)

fprintf('3) Выбраны модели: COST 231 Hata (макросоты) и UMiNLOS (микро- и фемтосоты)\n');

figure(1);
plot(d_km, PL_umi, 'r', 'LineWidth', 1.5);
hold on;
plot(d_km, PL_hata, 'b', 'LineWidth', 1.5);
plot(d_km, PL_wi_los, 'g--', 'LineWidth', 1.5);
plot(d_km, PL_wi_nlos, 'm', 'LineWidth', 1.5);
yline(MAPL_UL, 'c--', 'LineWidth', 1.2);
yline(MAPL_DL, 'y--', 'LineWidth', 1.2);
grid on;
xlabel('Расстояние d, км');
ylabel('Потери сигнала PL, дБ');
title('№3 Зависимость потерь сигнала от расстояния');
legend('UMiNLOS', 'COST 231 Hata', 'Walfish-Ikegami LOS', 'Walfish-Ikegami NLOS', 'MAPL\_UL', 'MAPL\_DL', 'Location', 'southeast');

% Задание 4 Радиус, площадь и количество базовых станций
% Макросоты (COST 231 Hata, 100 кв.км)
R_UL_macro = d_km(find(PL_hata >= MAPL_UL, 1));
R_DL_macro = d_km(find(PL_hata >= MAPL_DL, 1));
R_macro = min(R_UL_macro, R_DL_macro);
S_site_macro = 1.95 * R_macro^2; % площадь 3-секторной БС
N_macro = ceil(S_macro / S_site_macro);

fprintf('\n4) Макросоты (COST 231 Hata):\n');
fprintf('R_UL = %.3f км, R_DL = %.3f км, R_min = %.3f км\n', R_UL_macro, R_DL_macro, R_macro);
fprintf('Площадь одной БС = %.3f кв.км, Требуемое количество БС = %d\n', S_site_macro, N_macro);

figure(2);
plot(d_km, PL_hata, 'b', 'LineWidth', 1.5);
hold on;
yline(MAPL_UL, 'r--', 'LineWidth', 1.2);
yline(MAPL_DL, 'g--', 'LineWidth', 1.2);
xline(R_UL_macro, 'r:', 'LineWidth', 1.2);
xline(R_DL_macro, 'g:', 'LineWidth', 1.2);
grid on;
xlim([0 3]);
xlabel('Расстояние d, км');
ylabel('Потери сигнала PL, дБ');
title('№4 Радиус макросоты (COST 231 Hata)');
legend('COST 231 Hata', 'MAPL\_UL', 'MAPL\_DL', 'Location', 'southeast');

% Микро- и фемтосоты (UMiNLOS, 4 кв.км)
R_UL_micro = d_km(find(PL_umi >= MAPL_UL, 1));
R_DL_micro = d_km(find(PL_umi >= MAPL_DL, 1));
R_micro = min(R_UL_micro, R_DL_micro);
S_site_micro = 1.95 * R_micro^2; % площадь 3-секторной БС
N_micro = ceil(S_micro / S_site_micro);

fprintf('\nМикро- и фемтосоты (UMiNLOS):\n');
fprintf('R_UL = %.3f км (%.0f м), R_DL = %.3f км (%.0f м), R_min = %.3f км\n', R_UL_micro, R_UL_micro * 1000, R_DL_micro, R_DL_micro * 1000, R_micro);
fprintf('Площадь одной БС = %.3f кв.км, Требуемое количество БС = %d\n', S_site_micro, N_micro);

figure(3);
plot(d_m, PL_umi, 'r', 'LineWidth', 1.5);
hold on;
yline(MAPL_UL, 'b--', 'LineWidth', 1.2);
yline(MAPL_DL, 'g--', 'LineWidth', 1.2);
xline(R_UL_micro * 1000, 'b:', 'LineWidth', 1.2);
xline(R_DL_micro * 1000, 'g:', 'LineWidth', 1.2);
grid on;
xlim([0 2000]);
xlabel('Расстояние d, м');
ylabel('Потери сигнала PL, дБ');
title('№4 Радиус микросоты (UMiNLOS)');
legend('UMiNLOS', 'MAPL\_UL', 'MAPL\_DL', 'Location', 'southeast');
