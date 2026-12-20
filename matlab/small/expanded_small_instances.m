function [adSets, discounts, combinations] = expanded_small_instances()
benchmark = small_benchmark_setup();
adSets = cellfun(@(A) A(:,1:5), benchmark.Ads, 'UniformOutput', false);

A5 = [
     1,  9.3, 3, 2, 2;
     2,  9.5, 2, 1, 1;
     3,  9.6, 2, 3, 1;
     4,  9.7, 1, 2, 1;
     5, 10.0, 1, 1, 2;
     6, 10.1, 3, 1, 2;
     7, 10.3, 1, 1, 1;
     8, 10.4, 3, 2, 1;
     9, 10.8, 1, 1, 2;
    10, 11.0, 1, 2, 1;
    11, 11.0, 1, 1, 2;
    12, 11.0, 2, 3, 1
];
A6 = [
     1,  9.1, 3, 1, 2;
     2,  9.2, 3, 2, 3;
     3,  9.2, 1, 2, 1;
     4,  9.3, 3, 1, 3;
     5,  9.4, 2, 1, 2;
     6,  9.5, 3, 2, 2;
     7,  9.8, 2, 3, 2;
     8,  9.9, 1, 2, 1;
     9, 10.1, 1, 1, 2;
    10, 10.6, 1, 1, 2;
    11, 10.6, 1, 1, 2;
    12, 10.9, 3, 2, 1
];
adSets = [adSets, {A5, A6}];
setSlots = [2, 3, 2, 3, 2, 3];

dimensions = [4, 4; 5, 4; 6, 4];
viewing = load(fullfile(fileparts(mfilename('fullpath')), ...
    '..', '..', 'data', 'percentage_viewing_time.mat'), 'percentage');
discounts = cell(1, size(dimensions,1));
rows = zeros(size(dimensions,1)*numel(adSets), 8);
row = 0;
for banner = 1:size(dimensions,1)
    W = dimensions(banner,1);
    H = dimensions(banner,2);
    discounts{banner} = discount_banner_exact(zeros(H,W), viewing.percentage);
    for T = 2:3
        for adSet = find(setSlots == T)
            A = adSets{adSet};
            demand = sum(A(:,3).*A(:,4).*A(:,5));
            row = row+1;
            rows(row,:) = [banner, W, H, T, adSet, size(A,1), demand, W*H*T];
        end
    end
end
combinations = array2table(rows, 'VariableNames', ...
    {'Banner','Width','Height','Slots','AdSet','AdCount','Demand','Capacity'});
combinations.MeetsDemand = combinations.Demand >= combinations.Capacity;
end
