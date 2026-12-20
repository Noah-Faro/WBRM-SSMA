% Errors:
% 0 - fits
% 1 - no space
% 2 - too high and out of bounds
% 3 - too wide and out of bounds
% 4 - too high and too wide and out of bounds

function[error] = ad_fits(banner, a, row, col)

error = 0;

% Ad width
w = a(3);

% Ad height
h = a(4);

[bh bw] = size(banner);

% If the ad goes out of bounds, no need to check for actual allocation space
if (col+w-1>bw)
    if (row+h-1>bh)
        error = 4;
        return;
    end
    error = 3;
    return;
end

if (row+h-1>bh)
    error = 2;
    return;
end

% Ad is not out of bounds. Check for free space
if(error == 0)
    banner_check = banner(row:row+h-1,col:col+w-1);
    if any(banner_check(:)),
        error = 1;
        return;
    end

end


