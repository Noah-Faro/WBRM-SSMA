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


% Number of ads
no_ads= 1000;

% Number of timeslots
timeslots = [3,5,8,10];

nalgorithms = 6; %number of algorithms
nresults = 2400*nbanners; %2400 results per banner

% create an empty matrix with all the results
results_test = zeros(1,21);
i=1;
maxIter = 50;

% primary sorting criteria alg x banner
prim = [-2,-2,-9,-2,-9;
    -2,-2,-9,-2,-9;
    -2,-2,-3,-2,-4;
    -2,-2,-9,-2,-9;
    -2,-2,-9,-2,-9;
    -3,4,-3,-2,-8];

% secondary sorting criteria alg x banner
sec = [-9,-9,-2,-9,-2;
    -9,-9,-2,8,-2;
    6,7,-2,-3,-9;
    -9,-6,-4,-6,-7;
    -9,-9,-2,-8,-4;
    -2,-8,-8,4,-9];

% options for RGRASP for all banners
options= [1,2,2,1,0.15;2,2,2,1,0.10;2,2,2,1,0.10;1,2,2,2,0.15;3,1,2,1,0.10];

ps = 10;
mg = 15;
cpr = 0.8;
mpr = 0.01;
mr = 0.05;

alg = 1;

no_ads_in_set = zeros(nbanners,length(timeslots));
cellArray_Adsets = cell(1,20);
i = 1;
for ban_iter=1:nbanners
    bh = b_dimensions(ban_iter,1);
    bw = b_dimensions(ban_iter,2);

    B = zeros(bh,bw);
    discount = discount_banner(B,percentage);

    for t_iter=1:length(timeslots)

        % Width of the ads
        width = max(10,min(min(bw,bh),ceil(min(bw,bh)/40.*abs(randn(no_ads,1)))*10));

        % Height of the ads
        height = max(10,min(min(bw,bh),ceil(min(bw,bh)/40*abs(randn(no_ads,1)))*10));

        % Ad ids, the quote meaning vertical
        ids = 1:no_ads;

        % Ad prices
        % Price per adpixel is proportional to the ad size with 20% variation
        price = (90+round(20.*rand(no_ads,1)))/10;

        % Ad frequencies uniform between 1 and number of time slots
        freq = randi([1, timeslots(t_iter)],no_ads,1);

        % Make table of ads
        Ads = [ids',price,width,height,freq];

        %here we adjust the number of ads so that the total area of all ads is approx. twice the bannersize.
        areasumindex = 0;
        areasum = 0;
        for iter=1:no_ads
            areasum = areasum + Ads(iter,3)*Ads(iter,4)*Ads(iter,5);
            if(areasum > 2*bw*bh*timeslots(t_iter))
                areasumindex = iter;
                break;
            end
        end
        Ads = prep_ads(Ads(1:iter,:));

        no_ads_in_set(ban_iter, t_iter) = iter;
        
        cellArray_Adsets{i} = Ads;
        i = i + 1;
    end
end
        