function benchmark = small_benchmark_setup()
%SMALL_BENCHMARK_SETUP Table 8 decoder settings and the four A1--A4 ad sets.
% The instance data and sort settings match benchmark_experiment.m.
% create set A1
a_1  = [ 1 ,  9.3 ,  3 ,  1 ,  1 ];
a_2  = [ 2 ,  9.4 ,  1 ,  1 ,  1 ];
a_3  = [ 3 ,  9.6 ,  1 ,  2 ,  1 ];
a_4  = [ 4 ,  9.9 ,  3 ,  2 ,  2 ];
a_5  = [ 5 ,  10.2 ,  1 ,  1 ,  1 ];
a_6  = [ 6 ,  10.5 ,  1 ,  3 ,  2 ];
a_7  = [ 7 ,  10.8 ,  3 ,  1 ,  2 ];
a_8  = [ 8 ,  10.9 ,  1 ,  1 ,  1 ];
A1 = [a_1; a_2; a_3; a_4; a_5; a_6; a_7; a_8];

% create set A2
a_1  = [ 1 ,  9.3 ,  2 ,  3 ,  2 ];
a_2  = [ 2 ,  9.4 ,  1 ,  1 ,  1 ];
a_3  = [ 3 ,  9.6 ,  1 ,  2 ,  3 ];
a_4  = [ 4 ,  9.9 ,  3 ,  2 ,  1 ];
a_5  = [ 5 ,  10.2 ,  2 ,  2 ,  2 ];
a_6  = [ 6 ,  10.5 ,  1 ,  3 ,  2 ];
a_7  = [ 7 ,  10.8 ,  3 ,  1 ,  2 ];
a_8  = [ 8 ,  10.9 ,  1 ,  1 ,  3 ];
A2 = [a_1; a_2; a_3; a_4; a_5; a_6; a_7; a_8];

% create set A3
a_1  = [ 1 ,  9.2 ,  2 ,  3 ,  1 ];
a_2  = [ 2 ,  9.6 ,  2 ,  3 ,  2 ];
a_3  = [ 3 ,  9.7 ,  1 ,  2 ,  2 ];
a_4  = [ 4 ,  9.8 ,  1 ,  1 ,  1 ];
a_5  = [ 5 ,  9.9 ,  1 ,  1 ,  1 ];
a_6  = [ 6 ,  10.1 ,  3 ,  2 ,  1 ];
a_7  = [ 7 ,  10.2 ,  3 ,  2 ,  2 ];
a_8  = [ 8 ,  10.3 ,  2 ,  1 ,  1 ];
a_9  = [ 9 ,  10.4 ,  2 ,  1 ,  1 ];
a_10  = [ 10 ,  10.6 ,  1 ,  1 ,  2 ];
a_11  = [ 11 ,  10.8 ,  1 ,  1 ,  2 ];
A3 = [a_1; a_2; a_3; a_4; a_5; a_6; a_7; a_8; a_9; a_10; a_11];

% create set A4
a_1  = [ 1 ,  9.1 ,  2 ,  3 ,  1 ];
a_2  = [ 2 ,  9.3 ,  2 ,  3 ,  2 ];
a_3  = [ 3 ,  9.5 ,  1 ,  2 ,  3 ];
a_4  = [ 4 ,  9.6 ,  1 ,  1 ,  3 ];
a_5  = [ 5 ,  9.8 ,  1 ,  1 ,  1 ];
a_6  = [ 6 ,  10.0 ,  3 ,  2 ,  1 ];
a_7  = [ 7 ,  10.2 ,  3 ,  2 ,  2 ];
a_8  = [ 8 ,  10.4 ,  2 ,  1 ,  3 ];
a_9  = [ 9 ,  10.6 ,  1 ,  1 ,  2 ];
a_10  = [ 10 ,  10.8 ,  1 ,  2 ,  3 ];
A4 = [a_1; a_2; a_3; a_4; a_5; a_6; a_7; a_8; a_9; a_10];


% initialize parameters
A1 = prep_ads(A1);
A2 = prep_ads(A2);
A3 = prep_ads(A3);
A4 = prep_ads(A4);
prim = [-3, -9, -3, 8;
    -3, -9, -9, -4;
    -3, 2, -9, -9;
    -2, -2, -2, -2;
    -9, 8, -9, 8;
    -9, -9, -9, -4];
sec = [-8, -8, -2, -6;
    -8, -8, -2, -9;
    -2, -9, -2, -2;
    -8, -8, -8, -8;
    -2, 4, -2, -2;
    -8, -3, -2, -9];

options = [2,1,2,2,0.05;1,1,2,1,0.05;1,1,1,2,0.15;2,1,1,2,0.05];

viewing = load(fullfile(fileparts(mfilename('fullpath')), ...
    '..', '..', 'data', 'percentage_viewing_time.mat'), 'percentage');
benchmark.Ads = {A1,A2,A3,A4};
benchmark.Width = [4;4;5;5];
benchmark.Height = [4;4;4;4];
benchmark.Slots = [2;3;2;3];
benchmark.Primary = prim;
benchmark.Secondary = sec;
benchmark.GraspOptions = options;
benchmark.Discounts = cell(1,4);
for i = 1:4
    B = zeros(benchmark.Height(i),benchmark.Width(i));
    benchmark.Discounts{i} = discount_banner_exact(B,viewing.percentage);
end
end
