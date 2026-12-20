function [B,t,alloc_i,Sbest,fillrate,popAllocatedAds,popPrices] = greedy_striping_algorithm_sort1wh(A, B, discount, primsort, secsort,sizeA)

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
% Init A0 iterator
i = 1;

% Set starting point
row=1;
col=1;

% counter for number of A0 allocated
alloc_i = 0;
Sbest = 0;
filled = 0;

%Finished?
finished=false;

% For the tall banner we allocate first from left to right, for the flat
% banner up->down

if (brows>=bcols)    %TALL BANNER
    % Highest value of height of allocated A0
    highrow=1;
    
    while (~finished && ~isempty(A0))
        found_ad = false;
        % get first ad in A0
        ad = A0(i,:);
        w = ad(3);
        h = ad(4);
        p = ad(2);
        
        % At the first allocation the new highrow is set to the height of
        % the current ad....
        row=highrow;
        
        if highrow+h > brows,
            %Als we nu buiten de banner geraken breaken en volgende ad
            %proberen.
            [A0rows A0cols] = size(A0);
            if((i+1)>A0rows) %Alle ads doorlopen, stop algoritme.
                finished=true;
            end
            i=i+1;
        else
            found_ad = true;
            highrow=highrow+h;
        end
        
        
        if(found_ad)
            % Select subset of A0 with lower height
            ix = find(A0(:,4)<=h);
            subset = A0(ix,:);
            subset = sortrows(subset,-4 );
            n_subset=length(subset(:,1));
            i_subset=1;
            
            %Nu we een subset hebben bepaald gaan we die helemaal aflopen en
            %proberen de ads uit de subset te plaatsen in deze strook.
            while (i_subset<=n_subset)
                % get current ad
                ad = subset(i_subset,:);
                w = ad(3);
                h = ad(4);
                p = ad(2);
                
                %Check if the advertisement fits on this location.
                if ad_fits(B,ad,row,col) == 0,
                    % Place the ad
                    [B,price] = place_ad(B,ad,row,col,discount);
                    alloc_i = alloc_i + 1;
                    filled = filled+ad(3)*ad(4);
                    Sbest = Sbest+price;
                    popPrices(ad(1)) = price;
                    %remove from A0 list
                    ix = find(A0(:,1)==ad(1));
                    A0(ix,:)=[];
                    %We are sure col stays within banner width, otherwise we
                    %would not have placed this ad.
                    if(col+w <= bcols)
                        col=col+w;
                    else %stroke is filled, move to next stroke.
                        col=1;
                        row=highrow;
                        i=1;
                        break;
                    end
                    i=1;
                end
                
                %Als we alle ads in de subset hebben doorlopen moeten we weer
                %een nieuwe stroke gaan beginnen, daartoe zetten we col=1.
                if(i_subset==n_subset)
                    col=1;
                end
                
                %Verhoog de teller; ga naar volgende ad in subset.
                i_subset = i_subset + 1;
            end
        end
    end
    
    
else %FLAT BANNER
    % Highest value of width of allocated A0
    highcol=1;
    while (~finished && ~isempty(A0))
        found_ad = false;
        % get first ad in A0
        ad = A0(i,:);
        w = ad(3);
        h = ad(4);
        p = ad(2);
        
        % At the first allocation the new highcol is set to the width of
        % the current ad....
        col=highcol;
        
        if (highcol+w > bcols)
            [A0rows A0cols] = size(A0);
            if((i+1)>A0rows) %Alle ads doorlopen, stop algoritme.
                finished=true;
            end
            i=i+1;
        else
            found_ad = true;
            highcol=highcol+w;
        end
        
        
        if(found_ad)            
            % Select subset of A0 with lower width
            ix = find(A0(:,3)<=w);
            subset = A0(ix,:);
            subset = sortrows(subset,-3 );
            n_subset=length(subset(:,1));
            i_subset=1;
            
            
            %Nu we een subset hebben bepaald gaan we die helemaal aflopen en
            %proberen de ads uit de subset te plaatsen in deze strook.
            while (i_subset<=n_subset)
                % get current ad
                ad = subset(i_subset,:);
                w = ad(3);
                h = ad(4);
                p = ad(2);
                
                %Check if the advertisement fits on this location.
                if ad_fits(B,ad,row,col) == 0 && w<highcol,
                    % Place the ad
                    [B,price] = place_ad(B,ad,row,col,discount);
                    alloc_i = alloc_i + 1;
                    filled = filled+ad(3)*ad(4);
                    Sbest = Sbest+price;
                    popPrices(ad(1)) = price;
                    %remove from A0 list
                    ix = find(A0(:,1)==ad(1));
                    A0(ix,:)=[];
                    %We are sure row stays within banner height, otherwise we
                    %would not have placed this ad.
                    if(row+h <= brows)
                        row=row+h;
                    else %stroke is filled, move to next stroke.
                        row=1;
                        col=highcol;
                        i=1;
                        break;
                    end
                    i=1;
                end
                
                %Als we alle ads in de subset hebben doorlopen moeten we weer
                %een nieuwe stroke gaan beginnen, daartoe zetten we row=1.
                if(i_subset==n_subset)
                    row=1;
                end
                
                %Verhoog de teller; ga naar volgende ad in subset.
                i_subset = i_subset + 1;
            end
        end
    end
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
