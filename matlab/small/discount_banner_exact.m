function [ discount ] = discount_banner_exact(B,percentage_viewing_time)
%DISCOUNT_BANNER calculate the discount matrix for the given banner B
% INPUT:
% B = the empty banner for which the discount matrix will be calculated
% percentage_viewing_time = the percentage of viewing time of blocks of 1
%                           by 1 pixel of an average website, according 
%                           to the articles 'Horizontal Attention Leans 
%                           Left' and 'Scrolling and Attention' (see thesis
%                           for full reference).
% 
% OUTPUT:
% discount: shows the discount percentage for each pixel of the banner
% (between 0 and 0.2, depending on the percentage viewing time) if the
% banner is placed at 100 pixel from the left side of the webpage, and 100 
% pixels from the top of the webpage

perc_per_100 = percentage_viewing_time(2:size(B,1)+1, 2:size(B,2)+1);

discount = 0.2*(max(perc_per_100(:))-perc_per_100)/(max(perc_per_100(:))-min(perc_per_100(:)));



end

