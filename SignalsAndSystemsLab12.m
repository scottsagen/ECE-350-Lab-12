% SignalsAndSystemsLab12
%% Part 3
% 3-2 
t = 0:0.01:10;

x1 = my_unit_step(t,1) - my_unit_step(t,2) + ...
     my_unit_step(t,3) - my_unit_step(t,4) + ...
     my_unit_step(t,5) - my_unit_step(t,6) + ...
     my_unit_step(t,7) - my_unit_step(t,8) + ...
     my_unit_step(t,9) - my_unit_step(t,10);

x2 = my_unit_step(t,2) - my_unit_step(t,6);

% 3-3
dt  = 0.01; % 10 ms
tk  = -2:dt:2;   

k  = my_unit_step(tk,0) - my_unit_step(tk,1);

h  = my_unit_step(-tk,0) - my_unit_step(-tk,1);    
th = tk;   

% 3-4 
[y1, ty1] = my_cont_conv(x1, t, h, th);
[y2, ty2] = my_cont_conv(x2, t, h, th);

figure;
subplot(2,1,1);
plot(t, x1, 'b', 'LineWidth', 1.5);
hold on;
plot(ty1, y1, 'r', 'LineWidth', 1.5);
title('SS x1(t) and Matched Filter Output y1(t)');
xlabel('Time (s)'); ylabel('Amplitude');
legend('x1(t)', 'y1(t)');

sample_times = 1:1:10;
samples_y1 = interp1(ty1, y1, sample_times);
stem(sample_times, samples_y1);

subplot(2,1,2);
plot(t, x2, 'b', 'LineWidth', 1.5);
hold on;
plot(ty2, y2, 'r', 'LineWidth', 1.5);
title('SS x2(t) and Matched Filter Output y2(t)');
xlabel('Time (s)'); ylabel('Amplitude');
legend('x2(t)', 'y2(t)');
grid on;

% 3-5
sample_times = 1:1:10;
samples_y2 = interp1(ty2, y2, sample_times);
stem(sample_times, samples_y2);

% 3-6, 3-7, 3-8 add noise, convolve, sample and plot
sigmas = [1/4, 1/2, 1];

for s = 1:numel(sigmas)
    sigma = sigmas(s);

    % noisy inputs
    x1n = x1 + sigma*randn(size(t));
    x2n = x2 + sigma*randn(size(t));

    % noisy signals vs clean
    figure;
    subplot(2,1,1);
    plot(t, x1n, 'b'); hold on; plot(t, x1, 'g', 'LineWidth', 1);
    title(sprintf('SS x1(t) + n(t),  \\sigma = %.3g', sigma)); grid on; xlabel('Time (s)'); ylabel('amp');
    legend('noisy','clean');

    subplot(2,1,2);
    plot(t, x2n, 'b'); hold on; plot(t, x2, 'g', 'LineWidth', 1);
    title(sprintf('SS x2(t) + n(t),  \\sigma = %.3g', sigma)); grid on; xlabel('Time (s)'); ylabel('amp');
    legend('noisy','clean');

    % matched filter
    [y1n, ty1n] = my_cont_conv(x1n, t, h, th);
    [y2n, ty2n] = my_cont_conv(x2n, t, h, th);

    % sample once per second
    s1 = interp1(ty1n, y1n, sample_times, 'linear', 'extrap');
    s2 = interp1(ty2n, y2n, sample_times, 'linear', 'extrap');

    % plot
    figure;
    subplot(2,1,1);
    plot(ty1n, y1n, 'r', 'LineWidth', 1.5); hold on;
    stem(sample_times, s1, 'filled'); grid on;
    title(sprintf('SS y_1(t) = (x_1+n)*h,  \\sigma=%.3g', sigma));
    xlabel('Time (s)'); ylabel('MF output'); legend('y_1','samples');

    subplot(2,1,2);
    plot(ty2n, y2n, 'r', 'LineWidth', 1.5); hold on;
    stem(sample_times, s2, 'filled'); grid on;
    title(sprintf('SS y_2(t) = (x_2+n)*h,  \\sigma=%.3g', sigma));
    xlabel('Time (s)'); ylabel('MF output'); legend('y_2','samples');

    % print amplitudes at sample times
    fprintf('\nσ = %.3g\n', sigma);
    fprintf('samples y1: '); fprintf('%.3f ', s1); fprintf('\n');
    fprintf('samples y2: '); fprintf('%.3f ', s2); fprintf('\n');
end