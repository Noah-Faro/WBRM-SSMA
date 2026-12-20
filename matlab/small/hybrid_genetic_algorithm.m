function [banners,time,alloc_counts,SbestGA,fillrateGA,freqrateGA,firstBest,freqrate2GA] = hybrid_genetic_algorithm(A, T, B, discount, prim, sec, alg, options_rect,options_piece,options_place,options_improv,maxIter,beta, ban_iter, ad_iter, ps, mg, cpr, mpr, mp, eliteCount)

% start timer to register running time
tic

% Initialise parameters (n : number of generations; pe : proportion for elite retention)
n = 0;
% populationSize = 10;
% maxGenerations = 50;
% crossoverProb = 0.9;
% mutationProb = 0.1;
% mutationPerc = 0.1;
populationSize = ps;
maxGenerations = mg;
crossoverProb = cpr;
mutationProb = mpr;
mutationPerc = mp;

if nargin < 20
    eliteCount = max(2, round(0.1 * populationSize));
end
validateattributes(eliteCount, {'numeric'}, ...
    {'scalar', 'integer', 'nonnegative', '<=', populationSize}, mfilename, 'eliteCount');
SbestGA = -Inf;

% Initialise a population of solutions (initialise dataframe for population) // Construction function
population = zeros(size(A,1), T, populationSize);
bannersPop = zeros(size(B,1), size(B,2), T, populationSize);
alloc_countsPop = zeros(populationSize,1);
SbestGAPop = zeros(populationSize,1);
fillrateGAPop = zeros(populationSize,1);
freqrateGAPop = zeros(populationSize,1);
freqrate2GAPop = zeros(populationSize,1);
% popAds = zeros(size(A,1), size(A,2), T, populationSize);

% construction function 1
for s = 1:populationSize
    % initialise dataframe for solution representation
    solution = zeros(size(A,1), T);
    for notYetSelectedSolNum = 1:size(A,1)
        % Create array with number of ones equal to the frequency that an
        % add should be shown and zeros for the rest of the values
        row = [ones(1, A(notYetSelectedSolNum,5)), zeros(1, T - A(notYetSelectedSolNum,5))];

        % Shuffle to get random order
        row = row(randperm(T));
        % Add created row to the solution matrix
        solution(notYetSelectedSolNum, :) = row;
    end
    % Add the created solution matrix to the population of solutions
    population(:, :, s) = solution;
end

% construction function 2
% for s = 1:populationSize
%     adNumbsShuffled = randperm(size(A,1));
%     % initialise dataframe for solution representation
%     solution = zeros(size(A,1), T);
%     spaceUsed = zeros(T,1);
%     for i = 1:size(A,1)
%         count = 0;
%         timeSlots = 1:T;
%         while count < A(adNumbsShuffled(i),5) && ~isempty(timeSlots)
%             used = false;
%             requiredSpace = A(adNumbsShuffled(i),3) * A(adNumbsShuffled(i),4);
%
%             % Try a random time slot
%             r1 = timeSlots(randi(length(timeSlots)));
%             if (spaceUsed(r1) + requiredSpace) <= size(B,1)*size(B,2)
%                 solution(adNumbsShuffled(i), r1) = 1;
%                 spaceUsed(r1) = spaceUsed(r1) + requiredSpace;
%                 count = count + 1;
%                 used = true;
%                 timeSlots(timeSlots == r1) = [];
%             else
%                 % Check if any time slot can possibly fit it (least-filled first)
%                 [sortedUsage, I] = sort(spaceUsed, "ascend");
%                 bestSlot = I(1);
%                 if (spaceUsed(bestSlot) + requiredSpace) <= size(B,1)*size(B,2)
%                     solution(adNumbsShuffled(i), bestSlot) = 1;
%                     spaceUsed(bestSlot) = spaceUsed(bestSlot) + requiredSpace;
%                     count = count + 1;
%                     used = true;
%                     timeSlots(timeSlots == bestSlot) = [];
%                 else
%                     % Can't fit anywhere — give up early and undo
%                     for t = 1:T
%                         if solution(adNumbsShuffled(i), t) == 1
%                             spaceUsed(t) = spaceUsed(t) - requiredSpace;
%                             solution(adNumbsShuffled(i), t) = 0;
%                         end
%                     end
%                     break;
%                 end
%             end
%
%             % last = false;
%             % r1 = timeSlots(randi(length(timeSlots)));
%             % e = 0;
%             % if (spaceUsed(r1) + A(adNumbsShuffled(i),3)*A(adNumbsShuffled(i),4)) <= size(B,1)*size(B,2)
%             %     solution(adNumbsShuffled(i), r1) = 1;
%             %     spaceUsed(r1) = spaceUsed(r1) + A(adNumbsShuffled(i),3)*A(adNumbsShuffled(i),4);
%             %     count = count + 1;
%             %     last = true;
%             % else
%             %     sortedSpaceUsed = spaceUsed;
%             %     [sortedSpaceUsed,I] = sort(sortedSpaceUsed,"ascend");
%             %     if (spaceUsed(I(1)) + A(adNumbsShuffled(i),3)*A(adNumbsShuffled(i),4)) <= 4*4
%             %         solution(adNumbsShuffled(i), r1) = 1;
%             %         spaceUsed(r1) = spaceUsed(r1) + A(adNumbsShuffled(i),3)*A(adNumbsShuffled(i),4);
%             %         count = count + 1;
%             %         last = true;
%             %         e = I(1);
%             %     end
%             % end
%             % timeSlots(timeSlots == r1) = [];
%             % if last && ~isempty(timeSlots) && e ~= 0
%             %     timeSlots(timeSlots == e) = [];
%             % elseif ~last && isempty(timeSlots)
%             %     for t = 1:T
%             %         if solution(adNumbsShuffled(i), t) == 1
%             %             spaceUsed(t) = spaceUsed(t) - A(adNumbsShuffled(i),3)*A(adNumbsShuffled(i),4);
%             %             solution(adNumbsShuffled(i),t) = 0;
%             %         end
%             %     end
%             %     break;
%             % end
%         end
%         if count < A(adNumbsShuffled(i),5) && count ~=0
%             warning('In soltuion %d Ad %d only got %d out of %d required slots', s, adNumbsShuffled(i), count, A(adNumbsShuffled(i),5));
%         end
%
%     end
%     % Add the created solution matrix to the population of solutions
%     population(:, :, s) = solution;
% end
% disp(population);
% for s = 1:populationSize
%     % Find allocation patterens for the different time slots using the
%     % specified allocation heuristic
%     allocatedSolution = zeros(T, 14);
%     alloc_countsT = 0;
%     SbestGAT = 0;
%     fillrateGAT = 0;
%     for timeslot= 1:T
%         % Copy
%         popAds = A;
%         numbDeleted = 0;
%         for a = 1:size(A,1)
%             if solution(a,timeslot) == 0
%                 popAds(a-numbDeleted,:) = [];
%                 numbDeleted = numbDeleted + 1;
%             end
%         end
%
%
%         if (alg==1) % Left justified method
%             [banner,t,alloc_count,Sbest,fillrate,allocatedAds] = left_justified_algorithm(popAds, B, discount, prim, sec,size(A,1));
%             popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
%             popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
%             bannersPop(:,:,timeslot, s) = banner;
%             alloc_countsT = sum(popAllocatedAds(:,s),1);
%             SbestGAT = SbestGAT + Sbest;
%             fillrateGAT = fillrateGAT + fillrate;
%         elseif(alg==2) % Orthogonal method
%             [banner,t,alloc_count,Sbest,fillrate,allocatedAds] = orthogonal_algorithm(popAds, B, discount, prim, sec,size(A,1));
%             popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
%             popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
%             bannersPop(:,:,timeslot, s) = banner;
%             alloc_countsT = sum(popAllocatedAds(:,s),1);
%             SbestGAT = SbestGAT + Sbest;
%             fillrateGAT = fillrateGAT + fillrate;
%         elseif(alg==3) % Greedy Stripper method with subsetsorting width/height
%             [banner,t,alloc_count,Sbest,fillrate,allocatedAds] = greedy_striping_algorithm_sort1wh(popAds, B, discount, prim, sec,size(A,1));
%             popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
%             popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
%             bannersPop(:,:,timeslot, s) = banner;
%             alloc_countsT = sum(popAllocatedAds(:,s),1);
%             SbestGAT = SbestGAT + Sbest;
%             fillrateGAT = fillrateGAT + fillrate;
%         elseif(alg==4) % Reactive GRASP algorithm
%
%             options = [options_rect,options_piece,options_place,options_improv,beta(count_beta)];
%             % fprintf('%d/9604, banner: %d/2, ad-set: %d/2, alg: %d/5, prim: %d, sec: %d, options: %d, %d, %d, %d, %d. \n', i, ban_iter, ad_iter, alg, prim, sec, options);
%             [banner,t,alloc_count,Sbest,improvementcount,fillrate,allocatedAds] = reactive_grasp_algorithm_local_search(popAds, B, discount, options_rect,options_piece,options_place,options_improv,maxIter,prim,sec,beta,size(A,1));
%             allocatedSolution(timeslot,:) = [ban_iter, ad_iter, alg, prim, sec, t, Sbest, alloc_count,fillrate,options_rect,options_piece,options_place,options_improv,beta];
%             popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
%             popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
%             bannersPop(:,:,timeslot, s) = banner;
%             alloc_countsT = sum(popAllocatedAds(:,s),1);
%             SbestGAT = SbestGAT + Sbest;
%             fillrateGAT = fillrateGAT + fillrate;
%             % i=i+1;
%
%         elseif(alg==5) % Partitioning left justified algorithm
%             [banner,t,alloc_count,Sbest,fillrate,allocatedAds] = partitioning_left_justified_algorithm(popAds, B, discount, prim, sec,size(A,1));
%             popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
%             popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
%             bannersPop(:,:,timeslot, s) = banner;
%             alloc_countsT = sum(popAllocatedAds(:,s),1);
%             SbestGAT = SbestGAT + Sbest;
%             fillrateGAT = fillrateGAT + fillrate;
%         elseif (alg==6 ) %Bottom right method
%             [banner,t,alloc_count,Sbest,fillrate,allocatedAds] = bottom_right_algorithm(popAds, B, discount, prim, sec,size(A,1));
%             popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
%             popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
%             bannersPop(:,:,timeslot, s) = banner;
%             alloc_countsT = sum(popAllocatedAds(:,s),1);
%             SbestGAT = SbestGAT + Sbest;
%             fillrateGAT = fillrateGAT + fillrate;
%         end
%         if alg~=4
%             allocatedSolution(timeslot,:) = [ban_iter, ad_iter, alg, prim, sec, t, Sbest, alloc_count,fillrate,0,0,0,0,0];
%             % i=i+1;
%         end
%     end
%     alloc_countsPop(s) = alloc_countsT;
%     SbestGAPop(s) = SbestGAT;
%     fillrateGAPop(s) = fillrateGAT;
%     allocatedPopulation(:, :, s) = allocatedSolution;
%
%     % Fitness Function: Evaluate every solution
%     R = 0;
%     for timeslot = 1:T
%         R = R + allocatedPopulation(timeslot, 7, s);
%     end
%     teller = 0;
%     noemer = 0;
%     for i = 1:size(popAllocatedAds,1)
%         if popAllocatedAds(i,s)==1 && popActualFrequencies(i,s) <= A(i,5)
%             teller = teller + (popActualFrequencies(i,s).*popActualFrequencies(i,s))./A(i,5);
%             noemer = noemer + A(i,5);
%         end
%     end
%     popFitness(s,1) = (teller .* R ) ./ noemer;
%
%     Rt = 0;
%     for timeslot = 1:T
%         Rt = Rt + allocatedPopulation(timeslot, 7, s);
%     end
%     R(s) = Rt;
%     if Rt == popFitness(s,1)
%         feasibleGAPop(s) = 1;
%         newSolutionFound = true;
%     else
%         disp('not found')
%     end
% end

while n < maxGenerations
    % fprintf('iteration %d.\n',n);

    % Find allocation patterens for the different time slots using the
    % specified allocation heuristic
    allocatedPopulation = zeros(T, 14, populationSize);
    popAllocatedAds = zeros(size(A,1), populationSize);
    popActualFrequencies = zeros(size(A,1), populationSize);
    popPrices = zeros(size(A,1), populationSize);
    for s = 1:populationSize
        allocatedSolution = zeros(T, 14);
        alloc_countsT = 0;
        SbestGAT = 0;
        fillrateGAT = 0;
        for timeslot= 1:T
            % Copy ads set; for each solution if in a certain time slot
            % that certain row is not displayed in this solution, delete
            % the row of ad info
            popAds = A;
            numbDeleted = 0;
            for a = 1:size(A,1)
                if population(a,timeslot,s) == 0
                    popAds(a-numbDeleted,:) = [];
                    numbDeleted = numbDeleted + 1;
                end
            end

            % Find allocation with the correct heuristic
            if (alg==1) % Left justified method
                [banner,t,alloc_count,Sbest,fillrate,allocatedAds,prices] = left_justified_algorithm(popAds, B, discount, prim, sec,size(A,1));
                popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
                popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
                popPrices(:,s) = popPrices(:,s) + prices;
                bannersPop(:,:,timeslot, s) = banner;
                alloc_countsT = sum(popAllocatedAds(:,s),1);
                SbestGAT = SbestGAT + Sbest;
                fillrateGAT = fillrateGAT + fillrate;
            elseif(alg==2) % Orthogonal method
                [banner,t,alloc_count,Sbest,fillrate,allocatedAds,prices] = orthogonal_algorithm(popAds, B, discount, prim, sec,size(A,1));
                popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
                popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
                popPrices(:,s) = popPrices(:,s) + prices;
                bannersPop(:,:,timeslot, s) = banner;
                alloc_countsT = sum(popAllocatedAds(:,s),1);
                SbestGAT = SbestGAT + Sbest;
                fillrateGAT = fillrateGAT + fillrate;
            elseif(alg==3) % Greedy Stripper method with subsetsorting width/height
                [banner,t,alloc_count,Sbest,fillrate,allocatedAds,prices] = greedy_striping_algorithm_sort1wh(popAds, B, discount, prim, sec,size(A,1));
                popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
                popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
                popPrices(:,s) = popPrices(:,s) + prices;
                bannersPop(:,:,timeslot, s) = banner;
                alloc_countsT = sum(popAllocatedAds(:,s),1);
                SbestGAT = SbestGAT + Sbest;
                fillrateGAT = fillrateGAT + fillrate;
            elseif(alg==4) % Reactive GRASP algorithm

                options = [options_rect,options_piece,options_place,options_improv,beta];
                popAds1 = popAds;
                popAds1(:,5) = [];
                % fprintf('%d/9604, banner: %d/2, ad-set: %d/2, alg: %d/5, prim: %d, sec: %d, options: %d, %d, %d, %d, %d. \n', i, ban_iter, ad_iter, alg, prim, sec, options);
                [banner,t,alloc_count,Sbest,improvementcount,fillrate,allocatedAds,prices] = reactive_grasp_algorithm_local_search(popAds1, B, discount, options_rect,options_piece,options_place,options_improv,maxIter,prim,sec,beta,size(A,1));
                allocatedSolution(timeslot,:) = [ban_iter, ad_iter, alg, prim, sec, t, Sbest, alloc_count,fillrate,options_rect,options_piece,options_place,options_improv,beta];
                popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
                popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
                popPrices(:,s) = popPrices(:,s) + prices;
                bannersPop(:,:,timeslot, s) = banner;
                alloc_countsT = sum(popAllocatedAds(:,s),1);
                SbestGAT = SbestGAT + Sbest;
                fillrateGAT = fillrateGAT + fillrate;
                % i=i+1;

            elseif(alg==5) % Partitioning left justified algorithm
                [banner,t,alloc_count,Sbest,fillrate,allocatedAds,prices] = partitioning_left_justified_algorithm(popAds, B, discount, prim, sec,size(A,1));
                popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
                popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
                popPrices(:,s) = popPrices(:,s) + prices;
                bannersPop(:,:,timeslot, s) = banner;
                alloc_countsT = sum(popAllocatedAds(:,s),1);
                SbestGAT = SbestGAT + Sbest;
                fillrateGAT = fillrateGAT + fillrate;
            elseif (alg==6 ) %Bottom right method
                [banner,t,alloc_count,Sbest,fillrate,allocatedAds,prices] = bottom_right_algorithm(popAds, B, discount, prim, sec,size(A,1));
                popAllocatedAds(:,s) = popAllocatedAds(:,s) | allocatedAds;
                popActualFrequencies(:,s) = popActualFrequencies(:,s) + allocatedAds;
                popPrices(:,s) = popPrices(:,s) + prices;
                bannersPop(:,:,timeslot, s) = banner;
                alloc_countsT = sum(popAllocatedAds(:,s),1);
                SbestGAT = SbestGAT + Sbest;
                fillrateGAT = fillrateGAT + fillrate;
            end
            if alg~=4
                allocatedSolution(timeslot,:) = [ban_iter, ad_iter, alg, prim, sec, t, Sbest, alloc_count,fillrate,0,0,0,0,0];
                % i=i+1;
            end
        end
        alloc_countsPop(s) = alloc_countsT;
        SbestGAPop(s) = SbestGAT;
        fillrateGAPop(s) = fillrateGAT;
        allocatedPopulation(:, :, s) = allocatedSolution;
    end

    % Fitness function and objective value with the flexible approach
    popFFitness = zeros(populationSize,1);
    for s = 1:populationSize
        fv = 0;

        number_of_allocated_ads = 0;
        number_of_freq_met = 0;

        number_of_freqs = 0;
        number_of_actual_freqs = 0;

        for i = 1:size(A,1)
            fv = fv + (popActualFrequencies(i,s)/A(i,5))*popPrices(i,s);

            if popActualFrequencies(i,s) > 0
                number_of_allocated_ads = number_of_allocated_ads + 1;
                if popActualFrequencies(i,s)==A(i,5)
                    number_of_freq_met = number_of_freq_met + 1;
                end

                number_of_freqs = number_of_freqs + popActualFrequencies(i,s);
                number_of_actual_freqs = number_of_actual_freqs + A(i,5);
            end
        end
        popFFitness(s) = fv;

        if number_of_allocated_ads > 0
            freqrateGAPop(s) = number_of_freq_met / number_of_allocated_ads;
            freqrate2GAPop(s) = number_of_freqs / number_of_actual_freqs;
        else
            freqrateGAPop(s) = 0;
            freqrate2GAPop(s) = 0;
        end
    end

    % Fitness Function: Evaluate every solution
    %     popFitness = zeros(populationSize,1);
    %     for s = 1:populationSize
    %         R = 0;
    %         for timeslot = 1:T
    %             R = R + allocatedPopulation(timeslot, 7, s);
    %         end
    %         teller = 0;
    %         noemer = 0;
    %         for i = 1:size(popAllocatedAds,1)
    %             if popAllocatedAds(i,s)==1 && popActualFrequencies(i,s) <= A(i,5)
    %                 teller = teller + (popActualFrequencies(i,s).*popActualFrequencies(i,s))./A(i,5);
    %                 noemer = noemer + A(i,5);
    %             end
    %         end
    %         popFitness(s) = (teller .* R ) ./ noemer;
    %     end
    %
    %     % sort the objective value, get all
    %     % best values;
    %     % if (n == maxGenerations-1)
    %     R = zeros(populationSize,1);
    %     for s = 1:populationSize
    %         Rt = 0;
    %         for timeslot = 1:T
    %             Rt = Rt + allocatedPopulation(timeslot, 7, s);
    %         end
    %         R(s) = Rt;
    %         if Rt == popFitness(s)
    %             feasibleGAPop(s) = 1;
    %         end
    %     end
    %     [sortedR,I] = sort(R,"descend");
    %
    %     % disp("iteration"+ n);
    %
    %     alloc_counts = alloc_countsPop(I(1));
    %     SbestGA = R(1);
    %     fillrateGA = fillrateGAPop(I(1));
    %     banners = bannersPop(:,:,:,I(1));
    %     feasibleGA = feasibleGAPop(I(1));

    [sortedFitness, ranking] = sort(popFFitness, "descend");
    if n == 0
        firstBest = sortedFitness(1);
    end
    if sortedFitness(1) > SbestGA
        best = ranking(1);
        SbestGA = sortedFitness(1);
        alloc_counts = alloc_countsPop(best);
        fillrateGA = fillrateGAPop(best);
        banners = bannersPop(:,:,:,best);
        freqrateGA = freqrateGAPop(best);
        freqrate2GA = freqrate2GAPop(best);
    end

    n = n + 1;
    if n == maxGenerations
        break;
    end

    % Keep the evaluated population and its fitness values paired while
    % constructing the next generation. Retain the original tournament pool
    % rule: remove the lowest-ranked individual for each elite copied.
    nextPopulation = zeros(size(population));
    nextPopulation(:,:,1:eliteCount) = population(:,:,ranking(1:eliteCount));
    eligible = 1:populationSize;
    eligible(ismember(eligible, ranking(populationSize-eliteCount+1:end))) = [];
    nextIndex = eliteCount + 1;
    while ~isempty(eligible)
        pairSize = min(2, numel(eligible));
        parents = zeros(1, pairSize);
        for k = 1:pairSize
            first = randi(numel(eligible));
            winner = first;
            if numel(eligible) > 1
                second = randi(numel(eligible));
                while second == first
                    second = randi(numel(eligible));
                end
                if popFFitness(eligible(second)) > popFFitness(eligible(first))
                    winner = second;
                end
            end
            parents(k) = eligible(winner);
            eligible(winner) = [];
        end

        children = population(:,:,parents);
        if pairSize == 2 && size(A,1) > 1 && rand < crossoverProb
            cut = randi(size(A,1)-1);
            children(cut+1:end,:,:) = children(cut+1:end,:,[2,1]);
            for k = 1:2
                if rand < mutationProb
                    for shuffle = 1:ceil(mutationPerc * size(A,1))
                        row = randi(size(A,1));
                        children(row,:,k) = children(row,randperm(T),k);
                    end
                end
            end
        end
        nextPopulation(:,:,nextIndex:nextIndex+pairSize-1) = children;
        nextIndex = nextIndex + pairSize;
    end
    population = nextPopulation;

    % Selection Function
    %     selectedPop = zeros(size(A,1), T, populationSize);
    %     [sortedFitness,I] = sort(popFitness,"descend");
    %     notYetSelectedSolNum = 1:populationSize;
    %     for e = 1:pe
    %         selectedPop(:, :, e) = population(:,:,I(e));
    %         notYetSelectedSolNum(notYetSelectedSolNum == I(e)) = [];
    %     end
    %
    %     e = pe + 1;
    %     while ~isempty(notYetSelectedSolNum)
    %         r1 = randi([1 length(notYetSelectedSolNum)],1,1);
    %         if length(notYetSelectedSolNum)~=1
    %             r2 = r1;
    %             while r2==r1
    %                 r2 = randi([1 length(notYetSelectedSolNum)],1,1);
    %             end
    %             if popFitness(notYetSelectedSolNum(r1)) >= popFitness(notYetSelectedSolNum(r2))
    %                 selectedPop(:,:,e)= population(:,:,notYetSelectedSolNum(r1));
    %                 e = e + 1;
    %                 notYetSelectedSolNum(r1) = [];
    %             elseif popFitness(notYetSelectedSolNum(r2)) > popFitness(notYetSelectedSolNum(r1))
    %                 selectedPop(:,:,e)= population(:,:,notYetSelectedSolNum(r2));
    %                 e = e + 1;
    %                 notYetSelectedSolNum(r2) = [];
    %             end
    %         else
    %             selectedPop(:,:,e)= population(:,:,notYetSelectedSolNum(r1));
    %             notYetSelectedSolNum(r1) = [];
    %         end
    %     end
    %     if e~=populationSize
    %         disp("start debugging at selection function");
    %     end
    %
    %     % Crossover Operator
    %     ns = 1;
    %     % population(:,:,ns) = selectedPop(:,:,I(1));
    %     % ns = ns + 1;
    %     % population(:,:,ns) = selectedPop(:,:,I(2));
    %     % ns = ns + 1;
    %     % selectedPop(:,:,1) = [];
    %     %         selectedPop(:,:,1) = [];
    %     while ~isempty(selectedPop)
    %         % generate a random number such that crossover condition is
    %         % satified with certain predetermined probability
    %         if rand < crossoverProb % crossover condition
    %             randomCutPoint = randi([1 size(A,1)-1],1,1);
    %
    %             newSolution1 = zeros(size(A,1), T);
    %             newSolution1(1:randomCutPoint, :) = selectedPop(1:randomCutPoint,:,1);
    %             newSolution1(randomCutPoint+1:end, :) = selectedPop(randomCutPoint+1:end,:,2);
    %
    %             newSolution2 = zeros(size(A,1), T);
    %             newSolution2(1:randomCutPoint, :) = selectedPop(1:randomCutPoint,:,2);
    %             newSolution2(randomCutPoint+1:end, :) = selectedPop(randomCutPoint+1:end,:,1);
    %
    %             % newSolution1 = zeros(size(A,1), T);
    %             % newSolution1 = selectedPop(1:randomCutPoint,:,1);
    %             % newSolution1 = selectedPop(randomCutPoint+1:end,:,2);
    %             %
    %             % newSolution2 = zeros(size(A,1), T);
    %             % newSolution2 = selectedPop(1:randomCutPoint,:,2);
    %             % newSolution2 = selectedPop(randomCutPoint+1:end,:,1);
    %
    %             selectedPop(:,:,1) = [];
    %             selectedPop(:,:,1) = [];
    %
    %             population(:,:,ns) = newSolution1;
    %             ns = ns + 1;
    %             population(:,:,ns) = newSolution2;
    %             ns = ns + 1;
    %         else % if crossover condition not met just add the two solutions
    %             population(:,:,ns) = selectedPop(:,:,1);
    %             ns = ns + 1;
    %             population(:,:,ns) = selectedPop(:,:,2);
    %             ns = ns + 1;
    %             selectedPop(:,:,1) = [];
    %             selectedPop(:,:,1) = [];
    %         end
    %     end
    %
    %     % Mutation Function
    %     for s = 1:populationSize
    %         if rand < mutationProb % mutation condition for a certain solution
    %             % mutate a certain row in a solution
    %             randomRowToMutate = randi([1 size(A,1)],1,1);
    %             row = population(randomRowToMutate,:,s);
    %             % Shuffle to get random order
    %             row = row(randperm(T));
    %             % Replace old row with created row to the solution matrix
    %             population(randomRowToMutate, :, s) = row;
    %         end
    %     end
end

time = toc;

end