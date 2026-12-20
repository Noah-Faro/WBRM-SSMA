function [ discount ] = discount_banner(B,percentage_viewing_time)
%DISCOUNT_BANNER calculate the discount matrix for the given banner B
% INPUT:
% B = the empty banner for which the discount matrix will be calculated
% percentage_viewing_time = the percentage of viewing time of blocks of 100
%                           by 100 pixels of an average website, according 
%                           to the articles 'Horizontal Attention Leans 
%                           Left' and 'Scrolling and Attention' (see thesis
%                           for full reference).
% 
% OUTPUT:
% discount: shows the discount percentage for each pixel of the banner
% (between 0 and 0.2, depending on the percentage viewing time) if the
% banner is placed at 100 pixel from the left side of the webpage, and 100 
% pixels from the top of the webpage

perc_per_100 = percentage_viewing_time(2:ceil(size(B,1)/100)+1, 2:ceil(size(B,2)/100)+1);

disc_per_100 = 0.2*(max(perc_per_100(:))-perc_per_100)/(max(perc_per_100(:))-min(perc_per_100(:)));

discount = zeros(100*size(disc_per_100));

for i =1:size(disc_per_100,1)
    for j =1:size(disc_per_100,2)
        discount(100*(i-1)+1:100*i,100*(j-1)+1:100*j) = disc_per_100(i,j)*ones(100);
    end
end

discount = discount(1:size(B,1),1:size(B,2));

end

