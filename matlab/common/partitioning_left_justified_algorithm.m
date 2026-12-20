function [B,t,alloc_count,Sbest,fillrate,popAllocatedAds,popPrices] = partitioning_left_justified_algorithm(A, B, discount, primsort, secsort,sizeA)
% PARTITIONIG_LEFT_JUSTIFIED_ALGORITHM The left justified algorithm as described in
% Boskamp(2011), adjusted for the location based price model. In the
% original algorithm, for each ad, it's checked if it fits at a position in
% the banner, starting at the left top of the banner. In this modification,
% we walk through the banner, starting on the left top of the square of 100
% pixels by 100 pixels, with the lowest discount, continuing with the
% second lowest discounted square, and so on...


% Start registering execution time
% tic

% To keep track of which ads are placed on the banner (one indicating that it is placed)
popAllocatedAds = zeros(sizeA,1);
% To keep track of the prices
popPrices = zeros(sizeA,1);

% Now sort rows in the specified way. Column 1 descending and column 4
% ascending. A0 is the ordered set of ads
A0 = sortrows(A,[primsort,secsort]);

% Initialize the number of ads, rows of the banner and columns of the banner
n = size(A0,1);
brows = size(B,1);
bcols = size(B,2);

% Keep track of allocated ads
alloc_count=0;
% Initialize the price of the banner
Sbest = 0;
filled = 0;

% Analyze discount matrix
nr_rows_square = size(discount,1);
nr_cols_square = size(discount,2);
discount_square = zeros(nr_rows_square*nr_cols_square,6);
ind=1;

for i=1:nr_rows_square
    for j=1:nr_cols_square
        disc = discount(i,j);
        row =i;
        col =j;
        row_square = 1;
        col_square = 1;
        size_square = 1;
        discount_square(ind,:) = [row,col,row_square,col_square,size_square,disc];
        ind=ind+1;
    end
end

%sort the squares to be filled, according to discount, breaking ties with
%size
discount_square = sortrows(discount_square,[6,-5]);

%For every ad in list A0, do this:
for i=1:n
    % Select a_i from A0, and get variables.
    SelectedA = [A0(i,1), A0(i,2), A0(i,3), A0(i,4),A0(i,5),A0(i,6)];
    
    square =1;
    finished = false;
    while square <= size(discount_square,1) && ~finished
        finished_square = false;
        
        % Set starting point
        row= discount_square(square,1);
        col= discount_square(square,2);
        
        %Now start looking for enough space.
        while ~finished_square
            if(B(row,col)==0)
                error = ad_fits(B,SelectedA,row,col);
                switch error
                    case 0 % Ad fits
                        [B,price] = place_ad(B, SelectedA, row,col,discount); % Place ad
                        filled = filled+SelectedA(6);
                        Sbest = Sbest+price;
                        popPrices(SelectedA(1)) = price;
                        alloc_count = alloc_count + 1; % Increase counter allocated ads
                        finished = true;
                        finished_square = true;
                        break;
                    case 1 % No space
                        if row - discount_square(square,1)+1<discount_square(square,3) %try next row same column
                            row=row+1;
                        else %all rows in this column finished, move to next column
                            if col - discount_square(square,2)+1<discount_square(square,4)
                                col=col+1;
                                row=discount_square(square,1);
                            else
                                finished_square = true;
                                break;
                            end
                        end
                    case 2 % Too high and out of bounds
                        if row == discount_square(square,1)
                            finished_square = true;
                            break;
                        else
                            row = discount_square(square,1);
                            if col - discount_square(square,2)+1<discount_square(square,4)
                                col=col+1;
                            else
                                finished_square = true;
                                break;
                            end
                        end
                    case 3 % Too wide and out of bounds
                        finished_square = true;
                        break;
                    case 4 % Too high and too wide and out of bounds
                        % Ad is bigger than banner.
                        finished_square =  true;
                        break;
                end
            else
                if row-discount_square(square,1)+1<discount_square(square,3) %try next row same column
                    row=row+1;
                else %all rows in this column finished, move to next column
                    if col-discount_square(square,2)+1<discount_square(square,4)
                        col=col+1;
                        row=discount_square(square,1);
                    else
                        finished_square = true;
                        break;
                    end
                end
            end
        end
        if finished_square
                square = square+1;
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

