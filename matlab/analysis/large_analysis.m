lbr = results_all_b_all_alg(1:24,:);
hbr = results_all_b_all_alg(25:48,:);
sbr = results_all_b_all_alg(49:72,:);
ssr = results_all_b_all_alg(73:96,:);
lrr = results_all_b_all_alg(97:120,:);

lbrbr_b1 = lbr(1:6,:);
lbrbr_b2 = lbr(7:12,:);
lbrbr_b3 = lbr(13:18,:);
lbrbr_b4 = lbr(19:24,:);

lbrbr_b1 = sortrows(lbrbr_b1,[-21,20]);
lbrbr_b2 = sortrows(lbrbr_b2,[-21,20]);
lbrbr_b3 = sortrows(lbrbr_b3,[-21,20]);
lbrbr_b4 = sortrows(lbrbr_b4,[-21,20]);

disp('lbr')
for b = 1:4
    if b ==1
        results = lbrbr_b1;
    elseif b==2
        results = lbrbr_b2;
    elseif b==3
        results = lbrbr_b3;
    elseif b ==4
        results = lbrbr_b4;
    end
    for r = 1:6
        if results(r,3) ==1
            fprintf(' & GA+LJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==2
            fprintf(' & GA+OA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==3
            fprintf(' & GA+GSA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==4
            fprintf(' & GA+RGRASP & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==5
            fprintf(' & GA+PLJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==6
            fprintf(' & GA+BRA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        end
    end
    disp('\hline')
end

hbrbr_b1 = hbr(1:6,:);
hbrbr_b2 = hbr(7:12,:);
hbrbr_b3 = hbr(13:18,:);
hbrbr_b4 = hbr(19:24,:);

hbrbr_b1 = sortrows(hbrbr_b1,[-21,20]);
hbrbr_b2 = sortrows(hbrbr_b2,[-21,20]);
hbrbr_b3 = sortrows(hbrbr_b3,[-21,20]);
hbrbr_b4 = sortrows(hbrbr_b4,[-21,20]);

disp('hbr')
for b = 1:4
    if b ==1
        results = hbrbr_b1;
    elseif b==2
        results = hbrbr_b2;
    elseif b==3
        results = hbrbr_b3;
    elseif b ==4
        results = hbrbr_b4;
    end
    for r = 1:6
        if results(r,3) ==1
            fprintf(' & GA+LJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==2
            fprintf(' & GA+OA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==3
            fprintf(' & GA+GSA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==4
            fprintf(' & GA+RGRASP & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==5
            fprintf(' & GA+PLJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==6
            fprintf(' & GA+BRA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        end
    end
    disp('\hline')
end

sbrbr_b1 = sbr(1:6,:);
sbrbr_b2 = sbr(7:12,:);
sbrbr_b3 = sbr(13:18,:);
sbrbr_b4 = sbr(19:24,:);

sbrbr_b1 = sortrows(sbrbr_b1,[-21,20]);
sbrbr_b2 = sortrows(sbrbr_b2,[-21,20]);
sbrbr_b3 = sortrows(sbrbr_b3,[-21,20]);
sbrbr_b4 = sortrows(sbrbr_b4,[-21,20]);

disp('sbr')
for b = 1:4
    if b ==1
        results = sbrbr_b1;
    elseif b==2
        results = sbrbr_b2;
    elseif b==3
        results = sbrbr_b3;
    elseif b ==4
        results = sbrbr_b4;
    end
    for r = 1:6
        if results(r,3) ==1
            fprintf(' & GA+LJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==2
            fprintf(' & GA+OA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==3
            fprintf(' & GA+GSA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==4
            fprintf(' & GA+RGRASP & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==5
            fprintf(' & GA+PLJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==6
            fprintf(' & GA+BRA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        end
    end
    disp('\hline')
end

ssrbr_b1 = ssr(1:6,:);
ssrbr_b2 = ssr(7:12,:);
ssrbr_b3 = ssr(13:18,:);
ssrbr_b4 = ssr(19:24,:);

ssrbr_b1 = sortrows(ssrbr_b1,[-21,20]);
ssrbr_b2 = sortrows(ssrbr_b2,[-21,20]);
ssrbr_b3 = sortrows(ssrbr_b3,[-21,20]);
ssrbr_b4 = sortrows(ssrbr_b4,[-21,20]);

disp('ssr')
for b = 1:4
    if b ==1
        results = ssrbr_b1;
    elseif b==2
        results = ssrbr_b2;
    elseif b==3
        results = ssrbr_b3;
    elseif b ==4
        results = ssrbr_b4;
    end
    for r = 1:6
        if results(r,3) ==1
            fprintf(' & GA+LJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==2
            fprintf(' & GA+OA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==3
            fprintf(' & GA+GSA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==4
            fprintf(' & GA+RGRASP & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==5
            fprintf(' & GA+PLJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==6
            fprintf(' & GA+BRA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        end
    end
    disp('\hline')
end


lrrbr_b1 = lrr(1:6,:);
lrrbr_b2 = lrr(7:12,:);
lrrbr_b3 = lrr(13:18,:);
lrrbr_b4 = lrr(19:24,:);

lrrbr_b1 = sortrows(lrrbr_b1,[-21,20]);
lrrbr_b2 = sortrows(lrrbr_b2,[-21,20]);
lrrbr_b3 = sortrows(lrrbr_b3,[-21,20]);
lrrbr_b4 = sortrows(lrrbr_b4,[-21,20]);

disp('llr')
for b = 1:4
    if b ==1
        results = lrrbr_b1;
    elseif b==2
        results = lrrbr_b2;
    elseif b==3
        results = lrrbr_b3;
    elseif b ==4
        results = lrrbr_b4;
    end
    for r = 1:6
        if results(r,3) ==1
            fprintf(' & GA+LJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==2
            fprintf(' & GA+OA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==3
            fprintf(' & GA+GSA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==4
            fprintf(' & GA+RGRASP & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==5
            fprintf(' & GA+PLJA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        elseif results(r,3) ==6
            fprintf(' & GA+BRA & %.4e & %.4f & %.4f & %.4f \\\\ \n', results(r,20), results(r,21), results(r,9), results(r,23));
        end
    end
    disp('\hline')
end
