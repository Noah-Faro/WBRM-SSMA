% Place ad on the banner at specified row and column
function[banner,price] = place_ad(banner, ad, row, col, discount)
 
% Ad width
w = ad(3);

% Ad height
h = ad(4);

% Ad id
id = ad(1);

banner(row:row+h-1,col:col+w-1) = id;
price = sum(sum(ad(2)*(1-discount(row:row+h-1,col:col+w-1))));

end
