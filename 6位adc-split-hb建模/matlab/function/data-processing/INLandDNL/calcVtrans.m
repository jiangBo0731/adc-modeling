function Vtrans = calcVtrans(H)
    % H: 1×2^Nbit 直方图

    Nt = sum(H);
    CH = cumsum(H);
    P = CH / Nt;
    Vtrans = -cos(pi * P);
end