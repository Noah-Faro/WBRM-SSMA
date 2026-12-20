br_b1 = second_benchmark_results(1:6,:);
br_b2 = second_benchmark_results(7:12,:);
br_b3 = second_benchmark_results(13:18,:);
br_b4 = second_benchmark_results(19:24,:);

br_b1 = sortrows(br_b1,-7);
br_b2 = sortrows(br_b2,-7);
br_b3 = sortrows(br_b3,-7);
br_b4 = sortrows(br_b4,-7);

for b = 1:4
    if b ==1
        benchmark_results = br_b1;
    elseif b==2
        benchmark_results = br_b2;
    elseif b==3
        benchmark_results = br_b3;
    elseif b ==4
        benchmark_results =br_b4;
    end
    for r = 1:6
        if benchmark_results(r,3) ==1
            fprintf(' & GA+LJA & %.4f & %.4f & %.4f & %.4f \\\\ \n', benchmark_results(r,6), benchmark_results(r,7), benchmark_results(r,9), benchmark_results(r,23));
        elseif benchmark_results(r,3) ==2
            fprintf(' & GA+OA & %.4f & %.4f & %.4f & %.4f \\\\ \n', benchmark_results(r,6), benchmark_results(r,7), benchmark_results(r,9), benchmark_results(r,23));
        elseif benchmark_results(r,3) ==3
            fprintf(' & GA+GSA & %.4f & %.4f & %.4f & %.4f \\\\ \n', benchmark_results(r,6), benchmark_results(r,7), benchmark_results(r,9), benchmark_results(r,23));
        elseif benchmark_results(r,3) ==4
            fprintf(' & GA+GRASP & %.4f & %.4f & %.4f & %.4f \\\\ \n', benchmark_results(r,6), benchmark_results(r,7), benchmark_results(r,9), benchmark_results(r,23));
        elseif benchmark_results(r,3) ==5
            fprintf(' & GA+PLJA & %.4f & %.4f & %.4f & %.4f \\\\ \n', benchmark_results(r,6), benchmark_results(r,7), benchmark_results(r,9), benchmark_results(r,23));
        elseif benchmark_results(r,3) ==6
            fprintf(' & GA+BRA & %.4f & %.4f & %.4f & %.4f \\\\ \n', benchmark_results(r,6), benchmark_results(r,7), benchmark_results(r,9), benchmark_results(r,23));
        end
    end
end