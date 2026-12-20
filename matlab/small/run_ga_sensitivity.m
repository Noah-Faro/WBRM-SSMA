function summary = run_ga_sensitivity(rerun,settingIDs)
%RUN_GA_SENSITIVITY Test combinations of the GA parameter level sets.
% Run without arguments to reuse matching results, or pass true to rerun all.
% For independent MATLAB processes, pass a disjoint vector of setting IDs.
arguments
    rerun (1,1) logical = false
    settingIDs {mustBeInteger,mustBePositive} = []
end

% The first value in each vector is the Table 7 setting.
crossoverRates = [.80 .90];
mutationRates = [.01 .10];
mutationFractions = [.05 .10];
eliteCounts = 2;
populationSizes = 8;
generationLimits = 10;
[c,r,f,e,p,g] = ndgrid(crossoverRates,mutationRates,mutationFractions, ...
    eliteCounts,populationSizes,generationLimits);
configs = table((1:numel(c))',c(:),r(:),f(:),p(:),g(:),e(:), ...
    'VariableNames',{'Setting','Crossover','MutationRate','MutationFraction', ...
    'Population','Generations','Elite'});
seeds = 301:303;
methods = ["GA+LJA"; "GA+OA"; "GA+GSA"; "GA+RGRASP"; "GA+PLJA"; "GA+BRA"];
optimum = [286.6398;423.8901;361.2110;532.7197]; % Table 9, A1--A4

folder = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'ga_sensitivity');
prefix = "small_grid";
if ~isfolder(folder)
    mkdir(folder);
end
checkpointFolder = fullfile(folder,prefix + "_parts");
rawFile = fullfile(folder,prefix + "_runs.csv");
if ~isempty(settingIDs)
    assert(all(settingIDs <= height(configs),'all') && numel(unique(settingIDs)) == numel(settingIDs));
    configs = configs(settingIDs,:);
    if ~isfolder(checkpointFolder)
        mkdir(checkpointFolder);
    end
    rawFile = fullfile(checkpointFolder,"part_" + min(settingIDs) + ".csv");
end
[seed,config,method,instance] = ndgrid(seeds,1:height(configs),1:6,1:4);
runs = configs(config(:),:);
runs.InstanceID = instance(:);
runs.Algorithm = methods(method(:));
runs.Seed = seed(:);
runs.ExactObjective = optimum(instance(:));
runs.Objective = nan(height(runs),1);
runs.RuntimeSeconds = nan(height(runs),1);
if ~rerun
    files = [rawFile,fullfile(string(folder),"small_grid_runs.csv")];
    if isempty(settingIDs)
        checkpoints = dir(fullfile(checkpointFolder,'part_*.csv'));
        if ~isempty(checkpoints)
            files = [files, string({checkpoints.folder}) + filesep + string({checkpoints.name})];
        end
    end
    keys = {'Crossover','MutationRate','MutationFraction','InstanceID','Algorithm', ...
        'Seed','Population','Generations','Elite','ExactObjective'};
    for file = files
        if isfile(file)
            saved = readtable(file,'TextType','string');
            [found,source] = ismember(runs(:,keys),saved(:,keys));
            target = find(found & isnan(runs.Objective));
            runs.Objective(target) = saved.Objective(source(target));
            runs.RuntimeSeconds(target) = saved.RuntimeSeconds(source(target));
        end
    end
end
pending = find(isnan(runs.Objective))';
fprintf('Reusing %d runs; %d still to run.\n',height(runs)-numel(pending),numel(pending));
if ~isempty(pending)
    benchmark = small_benchmark_setup(); % A1--A4, discounts and Table 8 settings
    saveRng = rng;
    restoreRng = onCleanup(@() rng(saveRng));
    checkpointClock = tic;
    for k = pending
        i = instance(k);
        m = method(k);
        T = benchmark.Slots(i);
        B = zeros(benchmark.Height(i),benchmark.Width(i));
        options = benchmark.GraspOptions(i,:);
        rng(seed(k),'twister');
        [~,elapsed,~,revenue] = hybrid_genetic_algorithm(benchmark.Ads{i},T,B, ...
            benchmark.Discounts{i},benchmark.Primary(m,i),benchmark.Secondary(m,i), ...
            m,options(1),options(2),options(3),options(4),50,options(5), ...
            ceil(i/2),T,runs.Population(k),runs.Generations(k),runs.Crossover(k), ...
            runs.MutationRate(k),runs.MutationFraction(k),runs.Elite(k));
        assert(isfinite(revenue) && revenue <= optimum(i)+0.00005, ...
            'Invalid revenue for A%d, %s, seed %d.',i,methods(m),seed(k));
        runs.Objective(k) = revenue;
        runs.RuntimeSeconds(k) = elapsed;
        fprintf('%3d/%d | A%d | %s | setting %d | seed %d | %.4f\n', ...
            k,height(runs),i,methods(m),runs.Setting(k),seed(k),revenue);
        if toc(checkpointClock) >= 60
            writetable(runs(isfinite(runs.Objective),:),rawFile);
            checkpointClock = tic;
        end
    end
end
runs.OptimalityGapPct = 100*max(0,1-runs.Objective./runs.ExactObjective);
writetable(runs,rawFile);
if ~isempty(settingIDs)
    summary = table();
    return;
end

% All settings have the same number of runs for each instance and hybrid.
summary = configs;
summary.MeanGapPct = nan(height(summary),1);
summary.MedianSeconds = nan(height(summary),1);
for k = 1:height(summary)
    selected = runs.Setting == summary.Setting(k);
    summary.MeanGapPct(k,1) = mean(runs.OptimalityGapPct(selected));
    summary.MedianSeconds(k,1) = median(runs.RuntimeSeconds(selected));
end
summary = sortrows(summary,'MeanGapPct');
detail = groupsummary(runs,{'Setting','InstanceID','Algorithm'},'median', ...
    {'Objective','OptimalityGapPct','RuntimeSeconds'});
writetable(summary,fullfile(folder,prefix + "_summary.csv"));
writetable(detail,fullfile(folder,prefix + "_by_instance_and_hybrid.csv"));
disp(summary);
end
