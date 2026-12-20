%% BATCH1
% Batchrun of the first experiment. Compares 6 heuristic algorithms

% size banners: B1=4*4, B2 =4*5
b_dimensions = [4,4; 4,5];
nbanners = size(b_dimensions,1);

% load the precentages of discount
load(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'percentage_viewing_time.mat'));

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
% nresults = 168*4*4+1728*4+4;
nresults = 72*4+4;
second_benchmark_results =zeros(1,25);
allBanners = zeros(4,4,3,nresults);
i = 1;
maxIter = 50;
nalgorithms = 6;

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

ps = 8;
mg = 10;
cpr = 0.8;
mpr = 0.01;
mp = 0.05;

adset = 0;

for ban_iter = 1:2

    bh = b_dimensions(ban_iter,1);
    bw = b_dimensions(ban_iter,2);

    B = zeros(bh,bw);
    discount = discount_banner_exact(B,percentage);

    for t_iter =2:3
        if t_iter == 2 && ban_iter == 1
            A =A1;
            adset = 1;
        elseif t_iter == 3 && ban_iter == 1
            A =A2;
            adset = 2;
        elseif t_iter == 2 && ban_iter == 2
            A =A3;
            adset = 3;
        elseif t_iter == 3 && ban_iter == 2
            A =A4;
            adset = 4;
        end


        for alg =1:6

            % % heuristic
            if alg~=4
                fprintf('%d/..., banner: %d, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: 0,0,0,0,0. \n', i, ban_iter, t_iter, alg, ps, mg, cpr, mpr, mp, prim(alg,adset), sec(alg,adset));
            end
            if (alg==6 ) % GA with Bottom right method
                [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim(alg,adset), sec(alg,adset), alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
                avFillrateGA = fillrateGA./t_iter;
            elseif (alg==1) % GA with Left justified method
                [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim(alg,adset), sec(alg,adset), alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
                avFillrateGA = fillrateGA./t_iter;
            elseif(alg==2) % GA with Orthogonal method
                [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim(alg,adset), sec(alg,adset), alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
                avFillrateGA = fillrateGA./t_iter;
            elseif(alg==3) % GA with Greedy Stripper method with subsetsorting width/height
                [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim(alg,adset), sec(alg,adset), alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
                avFillrateGA = fillrateGA./t_iter;
            elseif(alg==4) % GA with Reactive GRASP algorithm
                options_rect = options(adset,1);
                options_piece = options(adset,2);
                options_place = options(adset,3);
                options_improv = options(adset,4);
                beta = options(adset,5);

                fprintf('%d/292, banner: %d, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: . \n', i, ban_iter, t_iter, alg, ps, mg, cpr, mpr, mp, prim(alg,adset), sec(alg,adset));
                [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim(alg,adset), sec(alg,adset), alg, options_rect,options_piece,options_place,options_improv,maxIter,beta, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
                avFillrateGA = fillrateGA./t_iter;
                second_benchmark_results(i,:) = [ban_iter, t_iter, alg, prim(alg,adset), sec(alg,adset), time, SbestGA, alloc_counts, avFillrateGA, ps, mg, cpr, mpr, mp,options_rect,options_piece,options_place,options_improv,beta,time/(bw*bh*(t_iter)),SbestGA/(bw*bh*(t_iter)),freqrate,freqrate2,firstBest,firstBest/(bw*bh*(t_iter))];
                i=i+1;


            elseif(alg==5) % GA with Partitioning left justified algorithm
                [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim(alg,adset), sec(alg,adset), alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
                avFillrateGA = fillrateGA./t_iter;
            end
            if alg~=4
                second_benchmark_results(i,:) = [ban_iter, t_iter, alg, prim(alg,adset), sec(alg,adset), time, SbestGA, alloc_counts, avFillrateGA, ps, mg, cpr, mpr, mp,0,0,0,0,0,time/(bw*bh*t_iter),SbestGA/(bw*bh*(t_iter)),freqrate,freqrate2,firstBest,firstBest/(bw*bh*(t_iter))];
                i=i+1;
            end
        end
    end
end

% for ban_iter = 1:2
%
%     bh = b_dimensions(ban_iter,1);
%     bw = b_dimensions(ban_iter,2);
%
%     B = zeros(bh,bw);
%     discount = discount_banner_exact(B,percentage);
%
%     for t_iter =2:3
%         if t_iter == 2 && ban_iter == 1
%             A =A1;
%             adset = 1;
%         elseif t_iter == 3 && ban_iter == 1
%             A =A2;
%             adset = 2;
%         elseif t_iter == 2 && ban_iter == 2
%             A =A3;
%             adset = 3;
%         elseif t_iter == 3 && ban_iter == 2
%             A =A4;
%             adset = 4;
%         end
%
%
%         for alg =1:6
%             for prim=-9:9
%                 for sec=-9:9
%                     if(prim~=0 && sec~=0 && prim~=1 && sec~=1 && prim~=-1 && sec~=-1 && prim~=sec && -(prim)~=sec && prim~=5 && sec~=5 && prim~=-5 && sec~=-5)
%
%                         % % heuristic
%                         if alg~=4
%                             fprintf('%d/..., banner: %d, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: 0,0,0,0,0. \n', i, ban_iter, t_iter, alg, ps, mg, cpr, mpr, mp, prim, sec);
%                         end
%                         if (alg==6 ) % GA with Bottom right method
%                             [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim, sec, alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
%                             avFillrateGA = fillrateGA./t_iter;
%                         elseif (alg==1) % GA with Left justified method
%                             [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim, sec, alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
%                             avFillrateGA = fillrateGA./t_iter;
%                         elseif(alg==2) % GA with Orthogonal method
%                             [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim, sec, alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
%                             avFillrateGA = fillrateGA./t_iter;
%                         elseif(alg==3) % GA with Greedy Stripper method with subsetsorting width/height
%                             [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim, sec, alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
%                             avFillrateGA = fillrateGA./t_iter;
%                         elseif(alg==4) % GA with Reactive GRASP algorithm
%
%                             if prim==-9 || prim==-2
%                                 if prim == -9
%                                     primr =-8;
%                                 else
%                                     primr= prim;
%                                 end
%                                 if sec < -5
%                                     secr = sec +1;
%                                 elseif sec > 5
%                                     secr = sec - 1;
%                                 else
%                                     secr =sec;
%                                 end
%                                 for options_rect =1:3
%                                     for options_piece =1:2
%                                         for options_place =1:2
%                                             for options_improv =1:2
%                                                 for count_beta =1:3
%                                                     options = [options_rect,options_piece,options_place,options_improv,beta(count_beta)];
%                                                     fprintf('%d/292, banner: %d, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: 1,2,2,1,5. \n', i, ban_iter, t_iter, alg, ps, mg, cpr, mpr, mp, primr, secr);
%                                                     % fprintf('%d/9604, banner: %d/2, timeslot: %d, alg: %d/6, ps: %d, mg: %d, cpr: %d, mrp: %d, mp: %d, prim: %d, sec: %d, options: %d, %d, %d, %d, %d. \n', i, ban_iter, t_iter, alg, psV(ps), mgV(mg), cprV(cpr), mprV(mrp), mpV(mp), prim, sec, options);
%                                                     [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, primr, secr, alg, options_rect,options_piece,options_place,options_improv,maxIter,beta(count_beta), ban_iter, t_iter, ps, mg, cpr, mpr, mp);
%                                                     avFillrateGA = fillrateGA./t_iter;
%                                                     second_benchmark_results(i,:) = [ban_iter, t_iter, alg, primr, secr, time, SbestGA, alloc_counts, avFillrateGA, ps, mg, cpr, mpr, mp,options_rect,options_piece,options_place,options_improv,beta(count_beta),time/(bw*bh*(t_iter)),SbestGA/(bw*bh*(t_iter)),freqrate,freqrate2,firstBest,firstBest/(bw*bh*(t_iter))];
%                                                     i=i+1;
%                                                 end
%                                             end
%                                         end
%                                     end
%                                 end
%                             end
%
%                         elseif(alg==5) % GA with Partitioning left justified algorithm
%                             [banners,time,alloc_counts,SbestGA,fillrateGA,freqrate,firstBest,freqrate2] = hybrid_genetic_algorithm(A, t_iter, B, discount, prim, sec, alg, 0, 0, 0, 0, 0, 0, ban_iter, t_iter, ps, mg, cpr, mpr, mp);
%                             avFillrateGA = fillrateGA./t_iter;
%                         end
%                         if alg~=4
%                             second_benchmark_results(i,:) = [ban_iter, t_iter, alg, prim, sec, time, SbestGA, alloc_counts, avFillrateGA, ps, mg, cpr, mpr, mp,0,0,0,0,0,time/(bw*bh*t_iter),SbestGA/(bw*bh*(t_iter)),freqrate,freqrate2,firstBest,firstBest/(bw*bh*(t_iter))];
%                             i=i+1;
%                         end
%                     end
%                 end
%             end
%         end
%
%     end
% end