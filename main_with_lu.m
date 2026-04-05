
% main_with_lu.m - Heart Rate Monitoring with LU Decomposition
clc; clear; close all;
cam = webcam;
frames = 300;
green_channel = zeros(1, frames);

disp('Capturing video...');
for k = 1:frames
    img = snapshot(cam);
    face = img(100:200, 150:250, :); % Simple ROI
    green_channel(k) = mean(mean(face(:, :, 2))); % Green channel
    imshow(img);
    drawnow;
end
clear cam;

% Signal Processing
Fs = 30; % Frame rate
t = (0:frames-1)/Fs;
y = detrend(green_channel); % Remove trend

% Create a square matrix from the signal (Hankel style)
n = 100;
Ymat = hankel(y(1:n), y(n:end));

% LU Decomposition of signal matrix
[L, U] = lu(Ymat);

% Use LU to solve a linear system Ymat * x = b
b = mean(Ymat, 2);
y_recovered = U \ (L \ b);

% Estimate heart rate from recovered signal
y_detrended = detrend(y_recovered);
Y = abs(fft(y_detrended));
f = (0:length(Y)-1)*Fs/length(Y);
bpm = f(Y == max(Y(1:floor(end/2)))) * 60;

% Plot
figure;
subplot(3,1,1); plot(t(1:length(y_recovered)), y_recovered); title('Recovered Signal from LU');
xlabel('Time (s)'); ylabel('Intensity');

subplot(3,1,2); plot(f, Y); title(['Heart Rate Estimate: ', num2str(bpm), ' BPM']);
xlabel('Frequency (Hz)'); ylabel('Amplitude');

subplot(3,1,3); imagesc(Ymat); title('Signal Matrix (Hankel Style)');
