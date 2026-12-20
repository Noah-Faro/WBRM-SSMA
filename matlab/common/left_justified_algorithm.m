function [B,t,alloc_count,Sbest,fillrate,popAllocatedAds,popPrices] = left_justified_algorithm(A, B, discount, primsort, secsort,sizeA)

% Start registering execution time
% tic

% To keep track of which ads are placed on the banner (one indicating that it is placed)
popAllocatedAds = zeros(sizeA,1);
% To keep track of the prices
popPrices = zeros(sizeA,1);

% Now sort rows in the specified way. Column 1 descending and column 4
% ascending. A0 is the ordered set of ads
A0 = sortrows(A,[primsort,secsort]);
filled =0;

% Initialize the number of ads, rows of the banner and columns of the banner
n = size(A0,1);
brows = size(B,1);
bcols = size(B,2);

% Keep track of allocated ads
alloc_count=0;
% Initialize the price of the banner 
Sbest = 0;

%For every ad in list A0, do this:
for i=1:n
    % Select a_i from A0, and get variables.
    SelectedA = [A0(i,1), A0(i,2), A0(i,3), A0(i,4),A0(i,5),A0(i,6)];
    finished = false;
    
    % Set starting point
    row=1;
    col=1;
    
    %Now start looking for enough space.
    while(~finished)
        
        if(B(row,col)==0)
            error = ad_fits(B,SelectedA,row,col);
            switch error
                case 0 % Ad fits
                    [B,price] = place_ad(B, SelectedA, row,col,discount); % Place ad
                    Sbest = Sbest+price;
                    popPrices(SelectedA(1)) = price;
                    filled = filled+SelectedA(6);
                    alloc_count = alloc_count + 1; % Increase counter allocated ads
                    finished = true;
                    break;
                case 1 % No space
                    if(row<brows) %try next row same column
                        row=row+1;
                    else %all rows in this column finished, move to next column
                        if(col<bcols)
                            col=col+1;
                            row=1;
                        else
                            finished = true;
                        end
                    end
                case 2 % Too high and out of bounds
                    row = 1;
                    if(col<bcols)
                        col=col+1;
                    else
                        finished = true;
                    end
                case 3 % Too wide and out of bounds
                    finished = true;
                    break;
                case 4 % Too high and too wide and out of bounds
                    % Ad is bigger than banner.
                    finished =  true;
                    break;
                otherwise % Should not happen...
                    disp('Start debugging!')
                    row = 1;
                    col = 1;
            end
        else
            if(row<brows) %try next row same column
                row=row+1;
            else %all rows in this column finished, move to next column
                if(col<bcols)
                    col=col+1;
                    row=1;
                else
                    finished = true;
                end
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

% End registering execution time
t = 0;

