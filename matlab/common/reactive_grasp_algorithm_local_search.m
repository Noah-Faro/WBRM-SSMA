function [bannerbest,t,alloc_count2,Sbest,improvementcount,fillrate,popAllocatedAds,popPrices] = reactive_grasp_algorithm_local_search(A, B, disc, option_rect,option_piece,option_place,option_improv,maxIter,prim,sec,bet,sizeA)
global discount options_rect options_piece options_place options_improv merging primsort secsort beta
% REACTIVE_GRASP_ALGORITHM_LOCAL_SEARCH Heuristic which uses a reactive
% grasp approach to solve the MAALP. The improvement phase of the algorithm
% is a local search
%
% INPUT:
% A = [id,maxpricepixel,width,height,totalsize,shape,proportionality,totalprice];
% B = zeros(bh,bw);
% disc = matrix with size(B), giving the percentage of discount, ranging
%            from 0-0.2 percent per pixel
%
% options_rect: (1) smallest
%               (2) lowest average discount
%               (3) random
% options_piece:(1) random in set {j|vj >=d*vmax}
%               (2) random from the 100(1-d)% best pieces
% options_place:(1) place piece closest to the corner banner
%               (2) place piece in the corner where the price of the piece
%                   is highest
% options_improv:(1) the beta% last added ads are removed in the improvement
%                   phase
%               (2) a random beta% of the ads is removed.
% maxIter = maximum number of iterations of the reactive grasp
%
% OUTPUT:
% B = filled banner
% t = computation time
% alloc_count = the number of ads allocated to the banner
% feval = max value objective function

% initialization
% tic;

% To keep track of which ads are placed on the banner (one indicating that it is placed)
popAllocatedAds = zeros(sizeA,1);
% To keep track of prices
popPrices = zeros(sizeA,1);

discount = disc;
options_rect = option_rect;
options_piece = option_piece;
options_place = option_place;
options_improv = option_improv;
merging = 1;
primsort = prim;
secsort = sec;
beta = bet;

D = 0.1:0.1:0.9;

improvementcount = 0;
Sbest = 0;
Sworst = inf;
nd = zeros(size(D));
sumSd = zeros(size(D));
pd = 1/size(D,2)*ones(size(D));
iter = 0;


% start GRASP
while iter < maxIter
    %iter
    % choose d, using probabilities pd
%     rnd = unifrnd(0,1);
    rnd = rand;
    cum_pd = 0;
    for i=1:size(D,2)
        if rnd>cum_pd && rnd<=cum_pd+pd(i)
            d = D(i);
            nd(i) = nd(i)+1;
            indexd =i;
        end
        cum_pd = cum_pd+pd(i);
    end
    iter = iter+1;
    
    % initialization
    
    % set of empty rectangles, with their properties:
    % The coordinates of the left top of the rectangle (beginning with the
    % total banner, this is (1,1));
    % The coordinates of the right bottom of the rectangle (at the start, this
    % is (size(B,1), size(B,2)));
    L = prep_rect([1,1, size(B,1), size(B,2)]);
    
    % set of pieces cut
    C = [];
    
    % solution
    S1 = 0;
    
    % the constructive phase has randomness
    random =1;
    
    % apply constructive phase
    [Anew,banner1,C,L,S1,alloc_count1] = constructive_phase(A,B,d,L,C,S1,random);
    
    % apply improvement phase
    [banner2,S2,alloc_count2,improved,filled] = improvement_phase(Anew,banner1,C,S1,L);
    
    improvementcount = improvementcount+improved;
    
    % update best and worst solutions
    if S2>Sbest
        Sbest = S2;
        bannerbest = banner2;
        filledbest =filled;
    end
    if S2<Sworst
        Sworst = S2;
    end
    
    sumSd(indexd) = sumSd(indexd)+S2;
    
    % update probabilities d
    if mod(iter,maxIter/5) == 0
        meand = sumSd./nd;
        mean_temp = mean(meand(~isnan(meand)));
        for i=1:size(meand,2)
            if isnan(meand(i))
                meand(i)=mean_temp;
            end
        end
        % calcultate mean, worst and best price per pixel
        meanppd = meand/(size(B,1)*size(B,2));
        Sworstpp = Sworst/(size(B,1)*size(B,2));
        Sbestpp = Sbest/(size(B,1)*size(B,2));
        % evaluate solutions
        evald = ((meanppd-Sworstpp)/(Sbestpp-Sworstpp));
        evald2 = pd+ evald/sum(evald);
        % update pd
        pd = evald2/sum(evald2);
%         evald = ((meand-Sworst)/(Sbest-Sworst)).^alfa; 
%         pd = evald2/sum(evald);
    end
end
fillrate = filledbest/(size(B,1)*size(B,2));

% Fill the vector that keeps track of which ads are placed correctly and
% the prices of every ad
for r = 1:size(B,1)
    for c = 1:size(B,2)
        if bannerbest(r,c)~=0
            popAllocatedAds(bannerbest(r,c)) = 1;
            idx=find(A(:,1)==bannerbest(r,c));
            popPrices(bannerbest(r,c)) = popPrices(bannerbest(r,c)) + A(find(A(:,1)==bannerbest(r,c)),2)*(1-disc(r,c));
        end 
    end
end

t=0;
end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [A,B,C,L,S1,alloc_count] = constructive_phase(A,B,d,L,C,S1,random)
global discount options_rect options_piece options_place merging primsort secsort
% CONSTRUCTIVE_PHASE constructs the initial solution banner1, with a total
% price of S1
% options_rect: (1) smallest
%               (2) lowest average discount
%               (3) random
% options_piece:(1) random in set {j|vj >=d*vmax}           (total price)
%               (2) random from the 100(1-d)% best pieces   (total price)
% options_place:(1) place piece closest to the corner banner
%               (2) place piece in the corner where the price of the piece
%               is highest


% initialization

% set of pieces still to cut must be sorted, according to primary and
% secundary sort
A = sortrows(A,[primsort,secsort]);

alloc_count = size(C,1);

done = false;

%fill banner
while ~done
    if options_rect==1 %sort L ascending with respect to size, breaking ties with min distance to corner
        L = sortrows(L,[5,7]);
    elseif options_rect==2 %sort L ascending with respect to average discount breaking ties with min distance to corner
        L = sortrows(L,[6,7]);
    elseif options_rect==3 %sort L random
        L = L(randperm(size(L,1)),:);
    end
    
    fitting_piece_found = false;
    nr_fitting_pieces = 0;
    rect = 1;
    Afitting = zeros(size(A));
    
    % check in which rectangle a piece fits
    while ~fitting_piece_found && rect<=size(L,1)
        if L(rect,10) == 0
            for i=1:size(A,1)
                if ad_fit(A(i,:), L(rect,:))
                    rectangle = L(rect,:);
                    nr_fitting_pieces = nr_fitting_pieces+1;
                    Afitting(nr_fitting_pieces,:) = A(i,:);
                    fitting_piece_found = true;
                end
            end
            if ~fitting_piece_found
                L(rect,10) = 1;
            end
        end
        if ~fitting_piece_found
            rect=rect+1;
        end
    end
    % adjust Afitting to the right size
    Afitting = Afitting(1:nr_fitting_pieces,:);
    
    % stop if there is no piece left which fits in a rectangle
    if ~fitting_piece_found
        done =true;
        break;
    end
    
    % select piece to pack, according to total price
    Afitting = sortrows(Afitting,[primsort,secsort]);
    if random ==1 % randomly choose piece
        if options_piece == 1 % select piece to pack at random in set {j |vj >= delta*vmax}
            if primsort<0 % descending sorted
                vmax = Afitting(1,-primsort);
                set_placeable = Afitting(Afitting(:,-primsort)>=d*vmax,:);
            else % ascending sorted
                vmin = Afitting(1,primsort);
                set_placeable = Afitting(d*Afitting(:,primsort)<=d*vmin,:);
            end
        else % select piece to pack at random from the 100(1-delta)% best pieces
            nr_placeable = ceil(size(Afitting,1)*(1-d));
            set_placeable = Afitting(1:nr_placeable,:);
        end
        
        % choose random piece from the set placeable
        ad_placed = Afitting(ceil(rand*size(set_placeable,1)),:);
    else % choose piece deterministic
        ad_placed = Afitting(1,:);
    end
    % place piece_packed in rectangle L(rect,:)
    if options_place==1 % place piece_packed in corner of rectangle, closest to corner banner
        [~,corner] = min_distance(rectangle(1), rectangle(2), rectangle(3), rectangle(4), size(B,1), size(B,2));
    else % place piece_packed in corner with the lowest discount
        [~,corner] = min_discount(ad_placed(3), ad_placed(4), rectangle(1), rectangle(2), rectangle(3), rectangle(4));
    end
    
    
    if corner==1 % place piece top-left
        row = rectangle(1);
        col = rectangle(2);
    elseif corner==2 % place piece top-right
        row = rectangle(1);
        col = rectangle(4)-ad_placed(3)+1;
    elseif corner==3 % place piece bottom-left
        row = rectangle(3)-ad_placed(4)+1;
        col = rectangle(2);
    else % place piece bottom-right
        row = rectangle(3)-ad_placed(4)+1;
        col = rectangle(4)-ad_placed(3)+1;
    end
    [B,price] = place_ad(B,ad_placed,row,col,discount);
    S1= S1+price;
    
    alloc_count = alloc_count+1;
    
    % remove rectangle from L
    L = [L(1:rect-1,:); L(rect+1:end,:)];
    % remove piece packed from A
    index_piece_packed = find(A(:,1)==ad_placed(1));
    A = [A(1:index_piece_packed-1,:); A(index_piece_packed+1:end,:)];
    % add piece packed to C
    C = [C; [ad_placed,row,col,price]];
    
    % check if there are new rectangles created for L
    if rectangle(3)-rectangle(1)+1~=ad_placed(4) && rectangle(4)-rectangle(2)+1~=ad_placed(3) % rectangle is higher and wider than piece
        if corner ==1 % top-left
            % possibility 1
            rect1 = prep_rect([rectangle(1)+ad_placed(4), rectangle(2), rectangle(3), rectangle(4)]);
            rect2 = prep_rect([rectangle(1), rectangle(2)+ad_placed(3), rectangle(1)+ad_placed(4)-1, rectangle(4)]);
            % possibility 2
            rect3 = prep_rect([rectangle(1)+ad_placed(4), rectangle(2), rectangle(3), rectangle(2)+ad_placed(3)-1]);
            rect4 = prep_rect([rectangle(1), rectangle(2)+ad_placed(3), rectangle(3), rectangle(4)]);
        elseif corner ==2 % top-right
            % possibility 1
            rect1 = prep_rect([rectangle(1)+ad_placed(4), rectangle(2), rectangle(3), rectangle(4)]);
            rect2 = prep_rect([rectangle(1), rectangle(2), rectangle(1)+ad_placed(4)-1, rectangle(4)-ad_placed(3)]);
            % possibility 2
            rect3 = prep_rect([rectangle(1)+ad_placed(4), rectangle(4)-ad_placed(3)+1, rectangle(3), rectangle(4)]);
            rect4 = prep_rect([rectangle(1), rectangle(2), rectangle(3), rectangle(4)-ad_placed(3)]);
        elseif corner ==3 % bottom-left
            % possibility 1
            rect1 = prep_rect([rectangle(1), rectangle(2), rectangle(3)-ad_placed(4), rectangle(2)+ad_placed(3)-1]);
            rect2 = prep_rect([rectangle(1), rectangle(2)+ad_placed(3), rectangle(3), rectangle(4)]);
            % possibility 2
            rect3 = prep_rect([rectangle(1), rectangle(2), rectangle(3)-ad_placed(4), rectangle(4)]);
            rect4 = prep_rect([rectangle(3)-ad_placed(4)+1, rectangle(2)+ad_placed(3), rectangle(3), rectangle(4)]);
        else % bottom-right
            % possibility 1
            rect1 = prep_rect([rectangle(1), rectangle(2), rectangle(3)-ad_placed(4), rectangle(4)]);
            rect2 = prep_rect([rectangle(3)-ad_placed(4)+1, rectangle(2), rectangle(3), rectangle(4)-ad_placed(3)]);
            % possibility 2
            rect3 = prep_rect([rectangle(1), rectangle(4)-ad_placed(3)+1, rectangle(3)-ad_placed(4), rectangle(4)]);
            rect4 = prep_rect([rectangle(1), rectangle(2), rectangle(3), rectangle(4)-ad_placed(3)]);
        end
        
        % find biggest rectangle for both possibilities
        rect_new1 = [rect1; rect2];
        rect_new2 = [rect3; rect4];
        
        [rect_big1,ind_big1] = max(rect_new1(:,5));
        [rect_big2,ind_big2] = max(rect_new2(:,5));
        
        % check which possibility is better
        if min_order_fitting(A,rect_new1(ind_big1,:)) < min_order_fitting(A,rect_new2(ind_big2,:))
            rect_new = rect_new1;
        elseif min_order_fitting(A,rect_new1(ind_big1,:)) > min_order_fitting(A,rect_new2(ind_big2,:))
            rect_new = rect_new2;
        elseif rect_big1> rect_big2
            rect_new = rect_new1;
        else
            rect_new = rect_new2;
        end
        
    elseif rectangle(3)-rectangle(1)+1~=ad_placed(4) % rectangle is only higher than piece
        if corner ==1 || corner ==2 % ad placed on top
            rect_new = prep_rect([rectangle(1)+ad_placed(4), rectangle(2), rectangle(3), rectangle(4)]);
        else % ad placed on bottom
            rect_new = prep_rect([rectangle(1), rectangle(2), rectangle(3)-ad_placed(4), rectangle(4)]);
        end
        
    elseif rectangle(4)-rectangle(2)+1~=ad_placed(3) % rectangle is only wider than piece
        if corner ==1 || corner ==3 % ad placed on left side
            rect_new = prep_rect([rectangle(1), rectangle(2)+ad_placed(3), rectangle(3), rectangle(4)]);
        else % ad placed on right side
            rect_new = prep_rect([rectangle(1), rectangle(2), rectangle(3), rectangle(4)-ad_placed(3)]);
        end
        
    else % no new rectangles
        rect_new = [];
    end
    
    rect_add =[];
    % if there are new rectangles, try to merge them
    if merging==1;
        if size(rect_new,1)>0
            % try to merge new rectangles with each rectangle of L
            for i=1:size(rect_new,1) % for each new rectangle
                merged = false;
                iter_L =1;
                while ~merged && iter_L <=size(L,1) % while the new rectangle is not merged with one of L
                    [adja,type] = adjacent(rect_new(i,:),L(iter_L,:));
                    if adja % if two rectangles are adjacent
                        [merged, rect_merged] = merge_rectangles(rect_new(i,:),L(iter_L,:),type,A);
                        if merged % if the two rectangles are merged
                            L = [L(1:iter_L-1,:); L(iter_L+1:end,:)];
                            rect_add = [rect_add; rect_merged];
                        end
                        
                    end
                    iter_L = iter_L+1;
                end
                if ~merged % if the new rectangle is not merged with an existing one
                    rect_add = [rect_add; rect_new(i,:)];
                end
            end
            L= [L; rect_add];
        end
    else % not merging
        L = [L; rect_new];
    end
end
end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [dist, location] = min_distance(tlq, tlp, brq, brp, bh, bw)
% MIN_DISTANCE calculate the minimum distance of a rectangle to the corner
% of the banner
% location = (1) top-left
%            (2) top-right
%            (3) bottom-left
%            (4) bottom-right

% distance to top-left corner
distance_TL = sqrt((tlq-1)^2+(tlp-1)^2);
% distance to top-right corner
distance_TR = sqrt((tlq-1)^2+(bw-brp)^2);
% distance to bottom-left corner
distance_BL = sqrt((bh-brq)^2+(tlp-1)^2);
% distance to bottom-right corner
distance_BR = sqrt((bh-brq)^2+(bw-brp)^2);

[dist, location] = min([distance_TL, distance_TR, distance_BL, distance_BR]);

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [bool] = ad_fit(ad_prop, rect_prop)
% AD_FIT checks if an ad fits in the rectangle

% ad fits if width and height are smaller than those of the rectangle
if ad_prop(3) <= rect_prop(9) && ad_prop(4) <= rect_prop(8)
    bool = true;
else
    bool = false;
end

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [disc, location] = min_discount(adwidth, adheight, tlq, tlp, brq, brp)
global discount
% MIN_DISCOUNT calculate the total discount of the ad in each corner of the
% rectangle and returns the minimum discount
% location = (1) top-left
%            (2) top-right
%            (3) bottom-left
%            (4) bottom-right

% discount top-left corner
discount_TL = sum(sum(discount(tlq:tlq+adheight-1, tlp:tlp+adwidth-1)));
% discount top-right corner
discount_TR = sum(sum(discount(tlq:tlq+adheight-1, brp-adwidth+1:brp)));
% discount bottom-left corner
discount_BL = sum(sum(discount(brq-adheight+1:brq, tlp:tlp+adwidth-1)));
% discount bottom-right corner
discount_BR = sum(sum(discount(brq-adheight+1:brq, brp-adwidth+1:brp)));

[disc, location] = min([discount_TL, discount_TR, discount_BL, discount_BR]);

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [pos] = min_order_fitting(A,rectangle)
% MIN_ORDER_FITTING finds the first ad from A which fits in the rectangle,
% and returns its position. If none of the ads fit, it returns size(A,1)+1
fit = false;
pos = 0;
while ~fit && pos<size(A,1);
    pos = pos+1;
    if ad_fit(A(pos,:), rectangle)
        fit = true;
    end
end
if ~fit
    pos = pos+1;
end
end


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [rectangle] = prep_rect(rect)
global discount
% PREP_RECT prepares the rectangle, starting with the coordinates of the
% left-top and right bottom
% OUTPUT:
% Column(1,2):  The coordinates of the left top of the rectangle (beginning
%               with the total banner, this is (1,1));
% Column(3,4):  The coordinates of the right bottom of the rectangle (at
%               the start, this is (size(B,1), size(B,2)));
% Column(5):    The size of the rectangle;
% Column(6):    The average discount on the rectangle: for the total banner
%               this is the mean of the total matrix 'discount';
% Column(7):    The minimum distance to a corner of the banner;
% Column(8):    The height of the rectangle
% Column(9):    The width of the rectangle
% Column(10):   A flag which denotes if the rectangle is already tried to
%               fill (1), or not (0);

height = rect(3)-rect(1)+1;
width = rect(4)-rect(2)+1;
size_rect = height*width;
disc_aver = sum(sum(discount(rect(1):rect(3),rect(2):rect(4))))/size_rect;
dist_corn = min_distance(rect(1),rect(2),rect(3),rect(4),size(discount,1),size(discount,2));

rectangle = [rect, size_rect, disc_aver, dist_corn, height, width,0];

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [bool,type] = adjacent(rect1,rect2)
% ADJACENT Checks if 2 rectangles are adjacent to each other, and
bool = false;
type = 0;

if max(rect1(1),rect2(1)) - min(rect1(3), rect2(3)) == 1 % above each other
    if rect1(2) == rect2(2) && rect1(4) == rect2(4) % merge into 1 rectangle possible
        bool = true;
        type = 1;
    elseif rect1(2) == rect2(2) || rect1(4) == rect2(4) % merge into 2 rectangles possible
        bool = true;
        type = 2;
    elseif (rect1(2)<rect2(2) && rect1(4)<rect2(4) && rect1(4)>rect2(2)) || (rect2(2)<rect1(2) && rect2(4)<rect1(4) && rect2(4)>rect1(2)) % merge into 3 rectangles possible
        bool = true;
        type = 3;
    elseif (rect1(2)<rect2(2) && rect1(4)>rect2(4)) || (rect2(2)<rect1(2) && rect2(4)>rect1(4)) % merge into 3 rectangles possible
        bool = true;
        type = 4;
    end
end

if max(rect1(2),rect2(2)) - min(rect1(4), rect2(4)) == 1 % next to each other
    if rect1(1) == rect2(1) && rect1(3) == rect2(3) % merge into 1 rectangle possible
        bool = true;
        type = 5;
    elseif rect1(1) == rect2(1) || rect1(3) == rect2(3) % merge into 2 rectangles possible
        bool = true;
        type = 6;
    elseif (rect1(1)<rect2(1) && rect1(3)<rect2(3) && rect1(3)>rect2(1)) || (rect2(1)<rect1(1) && rect2(3)<rect1(3) && rect2(3)>rect1(1)) % merge into 3 rectangles possible
        bool = true;
        type = 7;
    elseif (rect1(1)<rect2(1) && rect1(3)>rect2(3)) || (rect2(1)<rect1(1) && rect2(3)>rect1(3)) % merge into 3 rectangles possible
        bool = true;
        type = 8;
    end
end

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [bool, rect_new] = merge_rectangles(rect1,rect2,type,A)
% MERGE_RECTANGLES checks if the two rectangles will be merged and if so,
% the merged rectangle(s) will be returned.

bool = false;

if type<5
    % check which rectangle is up
    if rect2(1)<rect1(1)
        temp = rect1;
        rect1 = rect2;
        rect2 = temp;
    end
    
    if type==1
        rect_new2 = prep_rect([rect1(1), rect1(2), rect2(3), rect1(4)]);
    elseif type==2
        if rect1(2) == rect2(2) && rect1(4) > rect2(4)
            rect3 = prep_rect([rect1(1), rect1(2), rect2(3), rect2(4)]);
            rect4 = prep_rect([rect1(1), rect2(4)+1, rect1(3), rect1(4)]);
        elseif rect1(2) == rect2(2) && rect1(4) < rect2(4)
            rect3 = prep_rect([rect1(1), rect1(2), rect2(3), rect1(4)]);
            rect4 = prep_rect([rect2(1), rect1(4)+1, rect2(3), rect2(4)]);
        elseif rect1(4) == rect2(4) && rect1(2) < rect2(2)
            rect3 = prep_rect([rect1(1), rect1(2), rect1(3), rect2(2)-1]);
            rect4 = prep_rect([rect1(1), rect2(2), rect2(3), rect2(4)]);
        else
            rect3 = prep_rect([rect2(1), rect2(2), rect2(3), rect1(2)-1]);
            rect4 = prep_rect([rect1(1), rect1(2), rect2(3), rect2(4)]);
        end
        rect_new2 = [rect3;rect4];
    elseif type==3
        if rect1(2) < rect2(2)
            rect3 = prep_rect([rect1(1), rect1(2), rect1(3), rect2(2)-1]);
            rect4 = prep_rect([rect1(1), rect2(2), rect2(3), rect1(4)]);
            rect5 = prep_rect([rect2(1), rect1(4)+1, rect2(3), rect2(4)]);
        else
            rect3 = prep_rect([rect2(1), rect2(2), rect2(3), rect1(2)-1]);
            rect4 = prep_rect([rect1(1), rect1(2), rect2(3), rect2(4)]);
            rect5 = prep_rect([rect1(1), rect2(4)+1, rect1(3), rect1(4)]);
        end
        rect_new2 = [rect3;rect4;rect5];
    elseif type==4
        if rect1(2) < rect2(2)
            rect3 = prep_rect([rect1(1), rect1(2), rect1(3), rect2(2)-1]);
            rect4 = prep_rect([rect1(1), rect2(2), rect2(3), rect2(4)]);
            rect5 = prep_rect([rect1(1), rect2(4)+1, rect1(3), rect1(4)]);
        else
            rect3 = prep_rect([rect2(1), rect2(2), rect2(3), rect1(2)-1]);
            rect4 = prep_rect([rect1(1), rect1(2), rect2(3), rect1(4)]);
            rect5 = prep_rect([rect2(1), rect1(4)+1, rect2(3), rect2(4)]);
        end
        rect_new2 = [rect3;rect4;rect5];
    end
else
    % check which rectangle is left
    if rect2(2)<rect1(2)
        temp = rect1;
        rect1 = rect2;
        rect2 = temp;
    end
    
    if type==5
        rect_new2 = prep_rect([rect1(1), rect1(2), rect2(3), rect1(4)]);
    elseif type==6
        if rect1(1) == rect2(1) && rect1(3) <rect2(3)
            rect3 = prep_rect([rect1(1), rect1(2), rect1(3), rect2(4)]);
            rect4 = prep_rect([rect1(3)+1, rect2(2), rect2(3), rect2(4)]);
        elseif rect1(1) == rect2(1) && rect1(3) >rect2(3)
            rect3 = prep_rect([rect1(1), rect1(2), rect2(3), rect2(4)]);
            rect4 = prep_rect([rect2(3)+1, rect1(2), rect1(3), rect1(4)]);
        elseif rect1(3) == rect2(3) && rect1(1) <rect2(1)
            rect3 = prep_rect([rect1(1), rect1(2), rect2(1)-1, rect1(4)]);
            rect4 = prep_rect([rect2(1), rect1(2), rect2(3), rect2(4)]);
        else
            rect3 = prep_rect([rect2(1), rect2(2), rect1(1)-1, rect2(4)]);
            rect4 = prep_rect([rect1(1), rect1(2), rect2(3), rect2(4)]);
        end
        rect_new2 = [rect3;rect4];
    elseif type==7
        if rect1(1) < rect2(1)
            rect3 = prep_rect([rect1(1), rect1(2), rect2(1)-1, rect1(4)]);
            rect4 = prep_rect([rect2(1), rect1(2), rect1(3), rect2(4)]);
            rect5 = prep_rect([rect1(3)+1, rect2(2), rect2(3), rect2(4)]);
        else
            rect3 = prep_rect([rect2(1), rect2(2), rect1(1)-1, rect2(4)]);
            rect4 = prep_rect([rect1(1), rect1(2), rect2(3), rect2(4)]);
            rect5 = prep_rect([rect2(3)+1, rect1(2), rect1(3), rect1(4)]);
        end
        rect_new2 = [rect3;rect4;rect5];
    elseif type==8
        if rect1(1) < rect2(1)
            rect3 = prep_rect([rect1(1), rect1(2), rect2(1)-1, rect1(4)]);
            rect4 = prep_rect([rect2(1), rect1(2), rect2(3), rect2(4)]);
            rect5 = prep_rect([rect2(3)+1, rect1(2), rect1(3), rect1(4)]);
        else
            rect3 = prep_rect([rect2(1), rect2(2), rect1(1)-1, rect2(4)]);
            rect4 = prep_rect([rect1(1), rect1(2), rect1(3), rect2(4)]);
            rect5 = prep_rect([rect1(3)+1, rect2(2), rect2(3), rect2(4)]);
        end
        rect_new2 = [rect3;rect4;rect5];
    end
end

rect_new1 = [rect1; rect2];

min_order1 = min(min_order_fitting(A,rect1),min_order_fitting(A,rect2));
if size(rect_new2,1)==1
    min_order2 = min_order_fitting(A,rect_new2(1,:));
elseif size(rect_new2,1)==2
    min_order2 = min(min_order_fitting(A,rect_new2(1,:)),min_order_fitting(A,rect_new2(2,:)));
elseif size(rect_new2,1)==3
    min_order2 = min([min_order_fitting(A,rect_new2(1,:)),min_order_fitting(A,rect_new2(2,:)),min_order_fitting(A,rect_new2(3,:))]);
end

if min_order1 <= min_order2
    rect_new = rect_new1;
else
    rect_new = rect_new2;
    bool = true;
end

% find biggest rectangle for both possibilities, break ties with highest discount average 

% rect_new1 = sortrows(rect_new1, [-5,-6]);
% rect_new2 = sortrows(rect_new2, [-5,-6]);


% % check which possibility is better and add new rectangles to L
% if min_order_fitting(A,rect_new1(1,:)) <= min_order_fitting(A,rect_new2(1,:))
%     rect_new = rect_new1;
% elseif min_order_fitting(A,rect_new1(1,:)) > min_order_fitting(A,rect_new2(1,:))
%     rect_new = rect_new2;
%     bool = true;
% elseif rect_big1>=rect_big2
%     rect_new = rect_new1;
% else
%     rect_new = rect_new2;
%     bool = true;
% end

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [B,S2,alloc_count,improved,filled] = improvement_phase(A,B,C,S1,L)
global merging primsort secsort
% IMPROVEMENT_PHASE improves the solution created in the constructive phase

Sold = S1;
Bold = B;
Cold = C;
alloc_countold = size(C,1);

L(:,10) = 0;

[A,B,C,S1,L,alloc_count] = remove_ads(A,B,C,S1,L);
A = sortrows(A,[primsort,secsort]);
i=1;

% try to merge the rectangles in L
if merging==1;
    while i<=size(L,1) % for each rectangle, try to merge
        merged = false;
        iter_L =1;
        while ~merged && iter_L <=size(L,1) % while the new rectangle is not merged with one of L
            [adja,type] = adjacent(L(i,:),L(iter_L,:));
            if adja % if two rectangles are adjacent
                [merged, rect_merged] = merge_rectangles(L(i,:),L(iter_L,:),type,A);
                if merged % if the two rectangles are merged
                    % remove old rectangles
                    L = [L(1:min(iter_L,i)-1,:); L(min(iter_L,i)+1:max(iter_L,i)-1,:);  L(max(iter_L,i)+1:end,:)];
                    % add new rectangles
                    L = [L; rect_merged];
                    % start over
                    i=0;
                    break;
                end
            end
            iter_L = iter_L+1;
        end
        i=i+1;
    end
end

% deterministic constructive phase
random = 0;
d=0;
[A,B,C,L,S2,alloc_count] = constructive_phase(A,B,d,L,C,S1,random);

filled = sum(C(:,5));
improved = false;
if S2>Sold
    improved = true;
else
    S2 = Sold;
    B=Bold;
    alloc_count = alloc_countold;
    filled = sum(Cold(:,5)); 
end

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [A,B,C,S1,L,alloc_count] = remove_ads(A,B,C,S1,L)
global options_improv beta
% REMOVE_ADS removes ads from the banner. Depending on
% options_improv, the 10% last added ads or a random 10% of the ads are
% removed.

% determine beta%
nr_ads_remove = ceil(beta*size(C,1));
if options_improv ==1 %remove beta% last
    %adjust A
    A=[A; C(end-nr_ads_remove+1:end,1:8)];
    %calculate price removed ads
    total_price_removed = sum(C(end-nr_ads_remove+1:end,11));
    
    %adjust B & L
    for i=1:nr_ads_remove
        row = C(end-nr_ads_remove+i,9);
        col = C(end-nr_ads_remove+i,10);
        height = C(end-nr_ads_remove+i,4);
        width = C(end-nr_ads_remove+i,3);
        
        B(row:row+height-1,col:col+width-1) = 0;
        rect_new = prep_rect([row,col,row+height-1,col+width-1]);
        L=[L;rect_new];
    end
    
    %adjust C
    C = C(1:end-nr_ads_remove,:);
else %remove beta% random
    %adjust A
    randomize_c = randperm(size(C,1));
    A=[A; C(randomize_c(1:nr_ads_remove)',1:8)];
    
    %calculate price removed ads
    total_price_removed = sum(C(randomize_c(1:nr_ads_remove),11));
    
    %adjust B & L
    for i=1:nr_ads_remove
        row = C(randomize_c(i),9);
        col = C(randomize_c(i),10);
        height = C(randomize_c(i),4);
        width = C(randomize_c(i),3);
        
        B(row:row+height-1,col:col+width-1) = 0;
        
        rect_new = prep_rect([row,col,row+height-1,col+width-1]);
        L=[L;rect_new];
    end
    
    %adjust C
    C = C(randomize_c(nr_ads_remove+1:end),:);
end

S1 = S1-total_price_removed;
alloc_count = size(C,1);

end