function y = my_unit_step(t,mu)
%Unit Step function u(t-mu)

%Inputs for t and mu
arguments (Input)
    t
    mu
end

%Outputs y
arguments (Output)
    y
end

%Makes y = 1 if t >= mu and y = 0 if t < mu
y = double(t >= mu);
end 