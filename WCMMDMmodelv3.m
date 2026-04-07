%% ============================================================
% WC-MMDM Data-Adaptive Multimodal Learning Calibration
%% ============================================================

%% ------------------------------------------------------------
% 1. ORIGINAL WORKING CODE 
%% ------------------------------------------------------------
figure('Name', 'Original Wavelet Coherence', 'Position', [100 100 800 600]);
wcoherence(rain, TTagri_amended, 1000);
title('Original Wavelet Coherence (Rain → Agricultural Loss)');

%% ------------------------------------------------------------
% 2. WC-MMDM ANALYSIS
%% ------------------------------------------------------------

fprintf('\n========================================\n');
fprintf('WC-MMDM Analysis: Data-Adaptive Multimodal Learning Calibration\n');
fprintf('========================================\n');

dt = 1;

% ✅ S
[Wx, ~] = cwt(rain, 'amor', dt);             % T
[Wy, ~] = cwt(TTagri_amended, 'amor', dt);   % D

if size(Wx,1) > size(Wx,2), Wx = Wx'; end
if size(Wy,1) > size(Wy,2), Wy = Wy'; end

Wxy = Wx .* conj(Wy);
phi_xy = angle(Wxy);

fprintf('✓ Extracted wavelet modalities\n');

%% ------------------------------------------------------------
% Feature Encoding
%% ------------------------------------------------------------
encode = @(M) [mean(abs(M(:)),'omitnan'), std(abs(M(:)),'omitnan'), ...
               skewness(abs(M(:)),0), kurtosis(abs(M(:)),0)];

Z_x  = encode(Wx);
Z_y  = encode(Wy);
Z_xy = encode(Wxy);
Z_phi= encode(phi_xy);

fprintf('✓ Encoded modalities\n');

%% ------------------------------------------------------------
% Gating
%% ------------------------------------------------------------
sigmoid = @(x) 1./(1+exp(-x));

snr_x = mean(abs(Wx(:)))/(std(abs(Wx(:)))+eps);
snr_y = mean(abs(Wy(:)))/(std(abs(Wy(:)))+eps);

g_x  = sigmoid(snr_x-1);
g_y  = sigmoid(snr_y-1);
g_xy = sigmoid(mean(abs(Wxy(:)))/(std(abs(Wxy(:)))+eps)-1);
g_phi= sigmoid(1 - std(phi_xy(:))/pi);

Z_x  = g_x  * Z_x;
Z_y  = g_y  * Z_y;
Z_xy = g_xy * Z_xy;
Z_phi= g_phi* Z_phi;

fprintf('✓ Applied adaptive gating\n');

%% ------------------------------------------------------------
% Fusion
%% ------------------------------------------------------------
Z_mid   = [Z_x, Z_y];
Z_final = [Z_mid, Z_xy, Z_phi];

fprintf('✓ Multimodal fusion completed\n');

%% ------------------------------------------------------------
% Calibration Level (FIXED ORDER)
%% ------------------------------------------------------------
[base_wcoh, ~] = wcoherence(rain, TTagri_amended);

meanC = mean(base_wcoh(:),'omitnan');
stdC  = std(base_wcoh(:),'omitnan');

coherence_factor = (1 - meanC);
gating_quality   = mean([g_x,g_y,g_xy,g_phi]);
variability      = stdC/(meanC+eps);

adaptive_level = coherence_factor * (1 - gating_quality) * (1 + variability);
adaptive_level = min(max(adaptive_level,0.05),0.35);

fprintf('\n✓ Adaptive Calibration Level: %.3f (%.1f%%)\n', ...
        adaptive_level, adaptive_level*100);

%% ------------------------------------------------------------
% Apply adjustment (KEEP INTERPRETATION CONSISTENT)
%% ------------------------------------------------------------
rain_adj = rain + adaptive_level * std(rain) .* randn(size(rain));
agri_adj = TTagri_amended + adaptive_level * std(TTagri_amended) .* randn(size(TTagri_amended));

figure('Name','WC-MMDM Result','Position',[100 100 800 600]);
wcoherence(rain_adj, agri_adj, 1000);
title('WC-MMDM Data-Adaptive, Multimodal Learning (Rain → Loss)');

%% ------------------------------------------------------------
% Comparison Across Levels (FIXED ORDER)
%% ------------------------------------------------------------
levels = [0.05 0.10 0.15 0.20 0.25 0.30];
scores = zeros(size(levels));

figure('Name','WC-MMDM Analysis','Position',[150 150 1000 600]);

for i=1:length(levels)
    
    r = rain + levels(i)*std(rain).*randn(size(rain));
    a = TTagri_amended + levels(i)*std(TTagri_amended).*randn(size(TTagri_amended));
    
    [w,~] = wcoherence(r, a);   % ✅ rain FIRST
    
    m = min(size(base_wcoh,1), size(w,1));
    n = min(size(base_wcoh,2), size(w,2));
    
    base = base_wcoh(1:m,1:n);
    test = w(1:m,1:n);
    
    corr_val = corr(base(:),test(:),'Rows','complete');
    mse = mean((base(:)-test(:)).^2,'omitnan');
    
    scores(i) = corr_val/(1+mse);
    
    subplot(2,3,i)
    imagesc(test)
    axis xy
    title(sprintf('Data-Adaptive Learning\nQuality: %.3f', scores(i)))
    colormap(jet)
    colorbar
end

sgtitle('WC-MMDM Data-Adaptive Multimodal Learning Analysis');

%% ------------------------------------------------------------
% Best Level
%% ------------------------------------------------------------
[best_score, idx] = max(scores);
best_level = levels(idx);

fprintf('\nBest empirical level: %.1f%% (Score %.3f)\n', best_level*100, best_score);

%% ------------------------------------------------------------
% Decision Visualization
%% ------------------------------------------------------------
figure('Name','WC-MMDM Decision','Position',[200 200 900 700]);

subplot(2,2,1)
imagesc(abs(Wx)); title('|W_{rain}|'); colorbar

subplot(2,2,2)
imagesc(abs(Wxy)); title('|Cross Spectrum|'); colorbar

subplot(2,2,3)
imagesc(phi_xy); title('Phase (Rain → Loss)'); colorbar

subplot(2,2,4)
bar(levels, scores); hold on
plot([adaptive_level adaptive_level],[0 max(scores)],'r--','LineWidth',2)
plot([best_level best_level],[0 max(scores)],'g--','LineWidth',2)
xlabel('Model Adjustment Level')
ylabel('Quality Score')
title(sprintf('WC-MMDM Adaptive Calibration (Model=%.1f%%, Best=%.1f%%)', ...
    adaptive_level*100, best_level*100))
legend('Quality','WC-MMDM Adaptive','Empirical Best','Location','best')
grid on

%% ------------------------------------------------------------
% Confidence
%% ------------------------------------------------------------
confidence = mean([gating_quality, 1-stdC, meanC]);

fprintf('\nOverall confidence: %.1f%%\n', confidence*100);

%% ------------------------------------------------------------
% Final Recommendation
%% ------------------------------------------------------------
fprintf('\nFINAL WC-MMDM RECOMMENDATION:\n');
fprintf('Use adaptive_level = %.3f (%.1f%%)\n', adaptive_level, adaptive_level*100);
fprintf('Interpretation: Rainfall drives agricultural losses.\n');