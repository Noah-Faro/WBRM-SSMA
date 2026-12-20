function [prims,secs] = primsecfunction(prim,sec)
prims = [" ", '' , '' , '' ];
secs = [" ", '' , '' , '' ];
for p=1:4
    if (prim(p) == -9)
        prims(p) = 'price desc.';
    elseif prim(p) == -8
        prims(p) = 'prop. desc.';
    elseif prim(p) == -6
        prims(p) = 'size desc.';
    elseif prim(p) == -4
        prims(p) = 'height desc.';
    elseif prim(p) == -3
        prims(p) = 'width desc.';
    elseif prim(p) == -2
        prims(p) = 'mpp desc.';
    elseif prim(p) == 2
        prims(p) = 'mpp asc.';
    elseif prim(p) == 4
        prims(p) = 'height asc.';
    elseif prim(p) == 8
        prims(p) = 'prop. asc.';
    end
end

for p=1:4
    if (sec(p) == -9)
        secs(p) = 'price desc.';
    elseif sec(p) == -8
        secs(p) = 'prop. desc.';
    elseif sec(p) == -6
        secs(p) = 'size desc.';
    elseif sec(p) == -4
        secs(p) = 'height desc.';
    elseif sec(p) == -3
        secs(p) = 'width desc.';
    elseif sec(p) == -2
        secs(p) = 'mpp desc.';
    elseif sec(p) == 2
        secs(p) = 'mpp asc.';
    elseif sec(p) == 4
        secs(p) = 'height asc.';
    elseif sec(p) == 8
        secs(p) = 'prop. asc.';
    end
end
end