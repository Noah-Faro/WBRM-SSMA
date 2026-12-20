function run_expanded_small(workers, instanceIDs, outputDir)
arguments
    workers (1,1) double = 4
    instanceIDs = 1:18
    outputDir (1,1) string = ""
end
[adSets, discounts, combinations] = expanded_small_instances();
benchmark = small_benchmark_setup();
folder = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'small_expanded');
if outputDir ~= ""
    folder = outputDir;
end
if ~isfolder(folder)
    mkdir(folder);
end
instanceData = [table2array(combinations(:,1:8)), double(combinations.MeetsDemand)];
primary = benchmark.Primary;
secondary = benchmark.Secondary;
graspOptions = benchmark.GraspOptions;
seed = 301;
save(fullfile(folder,'inputs.mat'),'adSets','discounts','instanceData', ...
    'primary','secondary','graspOptions','seed','-v7');
writetable(combinations,fullfile(folder,'instances.csv'));
if workers > 0
    try
        if isempty(gcp('nocreate'))
            parpool('Processes',workers);
        end
    catch err
        fprintf('Parallel pool unavailable: %s\n',err.message);
        workers = 0;
    end
end
parfor (k = 1:numel(instanceIDs), workers)
    i = instanceIDs(k);
    run_instance(i,instanceData(i,:),adSets,discounts,benchmark,seed,folder);
end
end

function run_instance(i,instance,adSets,discounts,benchmark,seed,folder)
csvFile = fullfile(folder,sprintf('hybrid_%02d.csv',i));
matFile = fullfile(folder,sprintf('hybrid_%02d.mat',i));
if isfile(csvFile) && isfile(matFile)
    return;
end
banner = instance(1);
W = instance(2);
H = instance(3);
T = instance(4);
adSet = instance(5);
A = prep_ads(adSets{adSet});
B = zeros(H,W);
discount = discounts{banner};
settingsID = adSet;
if settingsID > 4
    settingsID = settingsID-2;
end
options = benchmark.GraspOptions(settingsID,:);
methods = ["GA+LJA"; "GA+OA"; "GA+GSA"; "GA+RGRASP"; "GA+PLJA"; "GA+BRA"];
solutions = cell(6,1);
metrics = zeros(6,8);
for m = 1:6
    prim = benchmark.Primary(m,settingsID);
    sec = benchmark.Secondary(m,settingsID);
    rng(seed,'twister');
    [schedule,elapsed,~,revenue,fillrate,~,firstBest,freqrate] = ...
        hybrid_genetic_algorithm(A,T,B,discount,prim,sec,m,options(1), ...
        options(2),options(3),options(4),50,options(5),banner,T,8,10,.8,.01,.05,2);
    assert(all(ismember(schedule(:),[0; A(:,1)])));
    actual = zeros(size(A,1),1);
    gross = zeros(size(A,1),1);
    for a = 1:size(A,1)
        for t = 1:T
            mask = schedule(:,:,t)==A(a,1);
            if any(mask,'all')
                [r,c] = find(mask);
                assert(nnz(mask)==A(a,3)*A(a,4) && ...
                    max(c)-min(c)+1==A(a,3) && max(r)-min(r)+1==A(a,4));
                actual(a) = actual(a)+1;
                gross(a) = gross(a)+A(a,2)*sum(1-discount(mask));
            end
        end
    end
    assert(all(actual<=A(:,5)));
    assert(abs(sum(actual./A(:,5).*gross)-revenue)<1e-7);
    assert(abs(nnz(schedule)/numel(schedule)-fillrate/T)<1e-10);
    assert(abs(sum(actual)/sum(A(actual>0,5))-freqrate)<1e-10);
    solutions{m} = schedule;
    metrics(m,:) = [prim,sec,elapsed,revenue,fillrate/T,freqrate,firstBest,settingsID];
    fprintf('Instance %02d %s: %.6f in %.3f s\n',i,methods(m),revenue,elapsed);
end
results = array2table(metrics,'VariableNames',{'Primary','Secondary', ...
    'RuntimeSeconds','Objective','FillRate','FreqRate','FirstBest','SettingsAdSet'});
results = addvars(results,repmat(i,6,1),methods,repmat(seed,6,1), ...
    'Before',1,'NewVariableNames',{'InstanceID','Algorithm','Seed'});
save(matFile,'results','solutions','A','discount','instance','options','-v7');
writetable(results,csvFile);
end
