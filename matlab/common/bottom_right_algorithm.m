function [B,t,alloc_i,Sbest,fillrate,popAllocatedAds,popPrices] = bottom_right_algorithm(A, B, discount, primsort, secsort,sizeA)

% Start registering execution time
% tic

% To keep track of which ads are placed on the banner (one indicating that it is placed)
popAllocatedAds = zeros(sizeA,1);
% To keep track of the prices
popPrices = zeros(sizeA,1);

% Sort A0, Hoewel het algoritme bij sommige sorteringen nergens op slaat;
% lees: ascending width of height, dan weer afhankelijk van bannershape.
A0 = sortrows(A,[primsort,secsort]);

[brows, bcols] = size(B);
[bh, bw] =size(B);
% Init A0 iterator
i = 1;

% counter for number of A0 allocated
alloc_i = 0;
Sbest = 0;
filled = 0;

% For each ad
while i<=size(A0,1)
    % get current ad
%     disp(i)
%     disp(A0)
    ad = A0(i,:);
    w = ad(3);
    h = ad(4);
    p = ad(2);
    %Current col and row
    col=1;
    row=1;
    start = true;

    %...any other ad placed to the right must have a height less than
    % the height of the first ad in the current horizontal "stripe" (strook)
    if ad_fits(B,ad,row,col) == 0
        canmoveright = false;
        canmovedown = false;
        while canmoveright || canmovedown || start

            %Can we move up?
            if row<bh && ad_fits(B,ad,row+1,col) == 0
                canmovedown = true;
                start = false;
                row = row +1;
            else
                canmovedown = false;
            end

            %Can we move left?
            if col<bw && ad_fits(B,ad,row,col+1) == 0
                canmoveright = true;
                start=false;
                col = col +1;
            else
                canmoveright = false;
            end
            start = false;
        end

        % Place the ad
        [B,price] = place_ad(B,ad,row,col,discount);
        alloc_i = alloc_i + 1;
        filled = filled+ad(3)*ad(4);
        Sbest = Sbest+price;
        popPrices(ad(1)) = price;
%         %remove from A0 list
%         ix = find(A0(:,1)==ad(1));
%         A0(ix,:)=[];
    end
    i=i+1;
end

fillrate = filled/(brows*bcols);

% Fill the vector that keeps track of which ads are placed correctly
for r = 1:brows
    for c = 1:bcols
        if B(r,c)~=0
            popAllocatedAds(B(r,c)) = 1;
        end 
    end
end

t=0;