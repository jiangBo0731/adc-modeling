function H = buildHistogram(codes, Nbit)
   
   codes = codes(:);  
    H = zeros(1, 2^Nbit);
    for k = 1:length(codes)
        H(codes(k)+1) = H(codes(k)+1) + 1;
    end

   
    assert(sum(H) == length(codes), '总计数不等于Nt');
    missing_code = find(H == 0) - 1;
    if ~isempty(missing_code)
        fprintf('警告：发现%d个缺失码\n', length(missing_code));
    end
end