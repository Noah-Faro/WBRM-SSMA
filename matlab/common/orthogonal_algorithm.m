function [B,t,alloc_i,Sbest,fillrate,popAllocatedAds,popPrices] = orthogonal_algorithm(A, B, discount, primsort, secsort,sizeA)

% Start registering execution time
% tic

% To keep track of which ads are placed on the banner (one indicating that it is placed)
popAllocatedAds = zeros(sizeA,1);
% To keep track of the prices
popPrices = zeros(sizeA,1);

% Sort ads
A0 = sortrows(A,[primsort,secsort]);

% Initiate the number of ads, rows of the banner and columns of the banner
n = size(A0,1);
brows = size(B,1);
bcols = size(B,2);

% Init ads iterator
i = 1;

% Initialize the price of the banner 
Sbest = 0;

% Set starting point
row=1;
col=1;

firstplaced=false;

% counter for number of ads allocated
alloc_i = 0;

filled = 0;

%For every ad in list A0, do this:
while i<=n
    
    % Select a_i from A0, and get variables. (Ad Properties)
    SelectedA = [A0(i,1), A0(i,2), A0(i,3), A0(i,4),A0(i,5),A0(i,6)];
    
    foundplace=false;
    
    % First round always starts at (1,1) and is always free, so place first
    % ad if it fits within banner B boundaries.
    if(~firstplaced) %if nothing placed yet.
        if(ad_fits(B,SelectedA,row,col) == 0)
            [B,price] = place_ad(B,SelectedA, row,col,discount);
            filled = filled+SelectedA(6);
            firstplaced=true;
            foundplace=true;
            alloc_i = alloc_i + 1;
        end
        % If ad doesn't fit, the next ad will be tried.
    end
    
    
    % Next rounds we will consider horizontal blocks and vertical blocks,
    % starting from a position like {z,z} i.e. the same parameter for col
    % and row. There has to be placed an ad on {1,1} before this code
    % executes. That way we know for sure we can start at {2,2} with our
    % sub-algorithm.
    if(firstplaced && ~foundplace)
        
        %Set position variables to {2,2}, we always search from here untill
        %we find a possible position.
        row=2;
        col=2;
        
        rowscompleted = false;
        colscompleted = false;
        price=0;
        
        %Keep increasing the {z,z} until we found a possibility or we've
        %run out of bounds (for banner B)
        while(~foundplace && ~(rowscompleted && colscompleted))
            
            %We will keep a list of all possible positions were an ad can be
            %placed. In matlab it is represented by a matrix with 2 columns:
            %the y and x position, and each row represents another possibility.
            % reset M every time
            M = [];
            
            if(~colscompleted)
                %Search vertically upwards from {z,z}
                for p=1 : 1 : row
                    if(B(p,col)==0)
                        error = ad_fits(B,SelectedA,p,col);
                        
                        switch error
                            case 0 % fits
                                M = [M;p,col];
                                foundplace = true;
                            case 1 % no space, do nothing
                                
                            case 2 % out of bounds
                                break;
                            case 3 % out of bounds
                                break;
                            case 4 % out of bounds
                                break;
                        end
                    end
                    
                    %If the position didnt met the requirements, we'll try the next
                    %row. (or: for-loop proceeds).
                end
            end
            
            if(~rowscompleted)
                %Search horizontally to the left from {z,z}
                for q=1 : 1 : col
                    if(B(row,q)==0)
                        error = ad_fits(B,SelectedA,row,q);
                        
                        switch error
                            case 0 % fits
                                M = [M;row,q];
                                foundplace = true;
                            case 1 % no space, do nothing
                                
                            case 2 % out of bounds
                                break;
                            case 3 % out of bounds
                                break;
                            case 4 % out of bounds
                                break;
                        end
                    end
                    
                    %If the position didnt met the requirements, we'll try the next
                    %row. (or: for-loop proceeds).
                end
            end
            
            
            %Now we have a list with all possible positions on this {z,z}. We
            %have to choose the one from the list, that is the closest to the
            %upper-left corner. So we will take the position that contains the
            %lowest value found among all cols and rows in this list. This is
            %because {1,4} for example is better than {2,4}. Since 1 is the
            %smallest value found among these numbers, we'll pick that position
            %({1,4}).
            
            [MnrOfRows MnrOfColumns] = size(M);
            % If M has some records, process it.
            if(MnrOfRows>0)
                smallestvalue = M(1,1);
                indexnr = 0;
                for Mindex=1 : 1 : MnrOfRows
                    if(M(Mindex, 2)<=smallestvalue)
                        smallestvalue = M(Mindex, 2);
                        indexnr = Mindex;
                    end
                    if(M(Mindex, 1)<=smallestvalue)
                        smallestvalue = M(Mindex, 1);
                        indexnr = Mindex;
                    end
                end
                
                %So now we know which position is the best among the
                %possiblities, we have the index on which the ad is in M,
                %so we get that record and place the ad!
                BestRow = M(indexnr, 1);
                BestCol = M(indexnr, 2);
                
                %Place the ad
                [B,price] = place_ad(B,SelectedA,BestRow,BestCol,discount);
                filled = filled+SelectedA(6);
                %Increase counter
                alloc_i = alloc_i + 1;                
            end
            
            %Go to the next {z,z} if possible. Maybe there are not more
            %rows, than only increase column. Analog for other way round.
            %We also set the boolean rowscompleted/colscompleted that we
            %use in the while condition.
            if(row<brows)
                row=row+1;
            else
                rowscompleted = true;
            end
            
            if(col<bcols)
                col=col+1;
            else
                colscompleted = true;
            end
            
        end
    end
    Sbest = Sbest+price;
    popPrices(SelectedA(1)) = price;
    
    % Print resulting B after each round and increase i.
    %B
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

% End registering execution time
t =0;