function V0_hat = calcOffset(H, Nbit, A)
  
    Nn = sum(H(1 : 2^(Nbit-1)));
    Np = sum(H(2^(Nbit-1)+1 : 2^Nbit));

    V0_hat = A * sin((pi/2) * (Np - Nn) / (Np + Nn));
    fprintf('估计偏移电压：%.4f V\n', V0_hat);
end