%% BATCH2
% Batchrun of the second experiment. Compares 5 heuristic algorithms

% sizes banner
% 1. leader board (90*728)
% 2. half banner (60*234)
% 3. square button (125*125)
% 4. skyscraper (600*120)
% 5. large rectangle (280*336)
b_dimensions = [90, 728; 60, 234; 125, 125; 600, 120; 280, 336];
nbanners = size(b_dimensions,1);

% load matrix percentage
load(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'percentage_viewing_time.mat'));
load(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'large_instances.mat'), 'cellArray_Adsets');


% Number of ads
no_ads= 1000;

% Number of timeslots
timeslots = [3,5,8,10];

nalgorithms = 6; %number of algorithms
nresults = 2400*nbanners; %2400 results per banner

% create an empty matrix with all the results
results_all_b_all_alg = zeros(1,25);
i=1;
maxIter = 50;

% primary sorting criteria alg x banner
prim = [-2,-2,-9,-2,-9;
    -2,-2,-9,-2,-9;
    -2,-2,-3,-2,-4;
    -2,-2,-8,-2,-8; %RGRASP
    -2,-2,-9,-2,-9;
    -7,8,7,3,-2];

% -3,4,-3,-2,-9]; bra

% secondary sorting criteria alg x banner
sec = [-9,-9,-2,-9,-2;
    -9,-9,-2,8,-2;
    6,7,-2,-3,-9;
    -8,-5,-4,-5,-6; %RGRASP
    -9,-9,-2,-8,-4;
    3,-9,-9,2,-9];

% -2,-9,-9,4,-2]; bra

% options for RGRASP for all banners
options= [1,2,2,1,0.15;2,2,2,1,0.10;2,2,2,1,0.10;1,2,2,2,0.15;3,1,2,1,0.10];

ps = 10;
mg = 20;
cpr = 0.8;
mpr = 0.01;
mp = 0.05;

adset_iter = 1;

for ban_iter=1:5
    bh = b_dimensions(ban_iter,1);
    bw = b_dimensions(ban_iter,2);

    B = zeros(bh,bw);
    discount = discount_banner(B,percentage);

    for t_iter=1:4
        A = cellArray_Adsets{adset_iter};

        % % heuristic
        for alg=1:6
        if alg~=4
            fprintf('%d/120, banner: %d, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: 0,0,0,0,0. \n', i, ban_iter, timeslots(t_iter), alg, ps, mg, cpr, mpr, mp, prim(alg,ban_iter), sec(alg,ban_iter));
        end
        if (alg==1) % GA with Left justified method
            [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, timeslots(t_iter), B, discount, prim(alg,ban_iter), sec(alg,ban_iter), alg, 0, 0, 0, 0, 0, 0, ban_iter, ps, mg, cpr, mpr, mp);
            avFillrateGA = fillrateGA./timeslots(t_iter);
        elseif(alg==2) % GA with Orthogonal method
            [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, timeslots(t_iter), B, discount, prim(alg,ban_iter), sec(alg,ban_iter), alg, 0, 0, 0, 0, 0, 0, ban_iter, ps, mg, cpr, mpr, mp);
            avFillrateGA = fillrateGA./timeslots(t_iter);
        elseif(alg==3) % GA with Greedy Stripper method with subsetsorting width/height
            [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, timeslots(t_iter), B, discount, prim(alg,ban_iter), sec(alg,ban_iter), alg, 0, 0, 0, 0, 0, 0, ban_iter, ps, mg, cpr, mpr, mp);
            avFillrateGA = fillrateGA./timeslots(t_iter);
        elseif(alg==4) % GA with Reactive GRASP algorithm
            options_rect = options(ban_iter,1);
            options_piece = options(ban_iter,2);
            options_place = options(ban_iter,3);
            options_improv = options(ban_iter,4);
            beta = options(ban_iter,5);
            options1 = [options_rect,options_piece,options_place,options_improv,beta];
            fprintf('%d/120, banner: %d, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: %d, %d, %d, %d, %d. \n', i, ban_iter, timeslots(t_iter), alg, ps, mg, cpr, mpr, mp, prim(alg,ban_iter), sec(alg,ban_iter),options1);
            % fprintf('%d/9604, banner: %d/2, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: %d, %d, %d, %d, %d. \n', i, ban_iter, t_iter, alg,ps, mg, cpr, mpr, mp, prim, sec, options);
            [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, timeslots(t_iter), B, discount, prim(alg,ban_iter), sec(alg,ban_iter), alg, options_rect,options_piece,options_place,options_improv,maxIter,beta, ban_iter, ps, mg, cpr, mpr, mp);
            avFillrateGA = fillrateGA./timeslots(t_iter);
            results_all_b_all_alg(i,:) = [ban_iter, timeslots(t_iter), alg, prim(alg,ban_iter), sec(alg,ban_iter), time, SbestGA, alloc_counts, avFillrateGA, ps, mg, cpr, mpr, mp,options_rect,options_piece,options_place,options_improv,beta,time/(bw*bh*timeslots(t_iter)),SbestGA/(bw*bh*timeslots(t_iter)),freqrate,freqrate2,firstBest,firstBest/(bw*bh*timeslots(t_iter))];
            i=i+1;
        elseif(alg==5) % GA with Partitioning left justified algorithm
            [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, timeslots(t_iter), B, discount, prim(alg,ban_iter), sec(alg,ban_iter), alg, 0, 0, 0, 0, 0, 0, ban_iter, ps, mg, cpr, mpr, mp);
            avFillrateGA = fillrateGA./timeslots(t_iter);
        elseif(alg==6 ) % GA with Bottom right method
            [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, timeslots(t_iter), B, discount, prim(alg,ban_iter), sec(alg,ban_iter), alg, 0, 0, 0, 0, 0, 0, ban_iter, ps, mg, cpr, mpr, mp);
            avFillrateGA = fillrateGA./timeslots(t_iter);
        end
        if alg~=4
            results_all_b_all_alg(i,:) = [ban_iter, timeslots(t_iter), alg, prim(alg,ban_iter), sec(alg,ban_iter), time, SbestGA, alloc_counts, avFillrateGA, ps, mg, cpr, mpr, mp,0,0,0,0,0,time/(bw*bh*timeslots(t_iter)),SbestGA/(bw*bh*timeslots(t_iter)),freqrate,freqrate2,firstBest,firstBest/(bw*bh*timeslots(t_iter))];
%             disp(firstBest/(bw*bh*timeslots(t_iter)));
%             disp(SbestGA/(bw*bh*timeslots(t_iter)));
            i=i+1;
        end
        end
        adset_iter = adset_iter + 1;
    end
end
