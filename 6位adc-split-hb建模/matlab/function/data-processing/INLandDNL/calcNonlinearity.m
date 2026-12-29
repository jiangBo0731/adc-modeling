function [DNL, INL] = calcNonlinearity(Vtrans, Nbit)
    % Vtrans: 1×2^Nbit 转变电平向量
    % Nbit:   ADC位数

    LSB = 1 / 2^(Nbit-1);

    % DNL
    Vedge = [-1, Vtrans];
    W = diff(Vedge);
    DNL = W / LSB - 1;

    % INL
    Videal_trans = -1 + (1:2^Nbit) * LSB;
    INL = (Vtrans - Videal_trans) / LSB;
    INL = INL(1:end-1);
end