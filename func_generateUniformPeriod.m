function [period_x,period_y] = func_generateUniformPeriod(codebook, period)
    period_x = ones(length(codebook(:,1)),length(codebook(1,:))-1)*period;
    period_y = ones(length(codebook(:,1))-1,length(codebook(1,:)))*period;
end