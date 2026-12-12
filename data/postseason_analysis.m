clc;
clear;
close all;

data = readtable("analysis_data.csv");
head(data)
summary(data)
size(data)

data.Properties.VariableNames

required = {
    'player_id'
    'season'
    'll_wrc_plus'
    'hl_wrc_plus'
    'll_hl_difference'
    'overall_wrc_plus'
    'postseason_wrc_plus'
    'postseason_pa'
    };

validRows = ~any(ismissing(data(:, required)), 2);

analysisData = data(validRows, :);

analysisData.ll_hl_difference = ...
    analysisData.ll_wrc_plus - analysisData.hl_wrc_plus;

analysisData.performance_group = ...
    categorical(analysisData.ll_hl_difference > 0, ...
    [false true], {'LL <= HL', 'LL > HL'});

height(analysisData)

groupcounts(analysisData, 'performance_group')


% Model 1: LL-HL farkı
model1 = fitlm(analysisData, ...
    'postseason_wrc_plus ~ ll_hl_difference');

% Model 2: Genel wRC+
model2 = fitlm(analysisData, ...
    'postseason_wrc_plus ~ overall_wrc_plus');

% Model 3: LL-HL farkı + Genel wRC+
model3 = fitlm(analysisData, ...
    'postseason_wrc_plus ~ ll_hl_difference + overall_wrc_plus');

disp('MODEL 1')
disp(model1)

disp('MODEL 2')
disp(model2)

disp('MODEL 3')
disp(model3)


modelNames = ["Model 1"; "Model 2"; "Model 3"];

R2 = [
    model1.Rsquared.Ordinary
    model2.Rsquared.Ordinary
    model3.Rsquared.Ordinary
    ];

RMSE = [
    model1.RMSE
    model2.RMSE
    model3.RMSE
    ];

modelComparison = table(modelNames, R2, RMSE);

disp(modelComparison)

writetable(modelComparison, 'matlab_model_comparison.csv');


% Bootstrap ayarları
rng(42);

B = 2000;

playerIDs = unique(analysisData.player_id);
numberOfPlayers = numel(playerIDs);

bootstrapCoefficients = nan(B, 3);

% Intercept, LL-HL Difference, Overall wRC+

for b = 1:B

    % Oyuncuları yerine koyarak seç
    sampledIDs = playerIDs( ...
        randi(numberOfPlayers, numberOfPlayers, 1));

    % Seçilen oyuncuların tüm sezon kayıtlarını birleştir
    bootstrapSample = analysisData([],:);

    for j = 1:numberOfPlayers

        selectedRows = analysisData( ...
            analysisData.player_id == sampledIDs(j), :);

        bootstrapSample = [
            bootstrapSample
            selectedRows
            ];

    end

    % Modeli kur
    try
        bootModel = fitlm(bootstrapSample, ...
            'postseason_wrc_plus ~ ll_hl_difference + overall_wrc_plus');

        bootstrapCoefficients(b,:) = ...
            bootModel.Coefficients.Estimate';

    catch
        continue
    end

end

% Başarılı tekrarları tut
bootstrapCoefficients = bootstrapCoefficients( ...
    all(isfinite(bootstrapCoefficients), 2), :);

fprintf('Başarılı bootstrap sayısı: %d\n', ...
    size(bootstrapCoefficients,1));


% Katsayıların %95 bootstrap güven aralıkları
lowerCI = prctile(bootstrapCoefficients, 2.5, 1);
upperCI = prctile(bootstrapCoefficients, 97.5, 1);

coefficientNames = [
    "Intercept"
    "LL-HL Difference"
    "Overall wRC+"
    ];

bootstrapResults = table( ...
    coefficientNames, ...
    mean(bootstrapCoefficients, 1)', ...
    lowerCI', ...
    upperCI', ...
    'VariableNames', { ...
    'Coefficient', ...
    'BootstrapMean', ...
    'Lower95CI', ...
    'Upper95CI' ...
    });

disp(bootstrapResults)

writetable(bootstrapResults, ...
    'matlab_bootstrap_results.csv');

% Grafik 1: LL-HL farkı ve postseason wRC+
figure;

scatter(analysisData.ll_hl_difference, ...
    analysisData.postseason_wrc_plus, 25, 'filled');

hold on;

x = linspace( ...
    min(analysisData.ll_hl_difference), ...
    max(analysisData.ll_hl_difference), 100)';

y = predict(model1, ...
    table(x, 'VariableNames', {'ll_hl_difference'}));

plot(x, y, 'LineWidth', 2);

xlabel('LL wRC+ - HL wRC+');
ylabel('Postseason wRC+');
title('LL-HL Difference vs Postseason wRC+');

grid on;
hold off;

saveas(gcf, 'matlab_ll_hl_relationship.png');


% Grafik 2: Bootstrap katsayı dağılımı
figure;

histogram(bootstrapCoefficients(:,2), 35);

xline(0, '--', 'Zero');

xlabel('LL-HL Regression Coefficient');
ylabel('Frequency');
title('Player-Level Bootstrap Distribution');

grid on;

saveas(gcf, 'matlab_bootstrap_distribution.png');