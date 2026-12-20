function [A] = prep_ads(A)

% Compute x*y, aka the total pixels of an ad.
area = A(:, 3).*A(:, 4);
% Compute ratio width/height for selecting tall or flat ads
% If >1 then flat
shape = A(:, 3)./A(:, 4);
% Proportionality
prop = abs(log(shape));
% Total maximumprice
price = area.*A(:,2);
% Create new matrix; add a column with the total pixels.
A = [A, area, shape, prop, price];