primsec = sortrows(second_benchmark_results, [3,1,2]);
i=1;
for r=1:6
    prim = zeros(4,1);
    sec = zeros(4,1);
    for rr=0:3
        prim(rr+1) = primsec(i,4);
        sec(rr+1) = primsec(i,5);
        i = i +1;
    end
    [prims,secs] = primsecfunction(prim,sec);
    fprintf('& Primary & '+prims(1)+ ' & '+prims(2)+ ' & '+prims(3)+ ' & '+prims(4)+ '\\\\ \n');
    fprintf(' & Secondary & '+secs(1)+ ' & '+secs(2)+ ' & '+secs(3)+ ' & '+secs(4)+ '\\\\ \n');
    disp('\hline');
end