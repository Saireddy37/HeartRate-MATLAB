
% main.m - Camera-based Heart Rate Monitoring
clc; clear; close all;
cam = webcam; % Connect to webcam
frames = 300; % Number of frames to record (~10 sec at 30 fps)
green_channel = zeros(1, frames);

disp('Capturing video...');
for k = 1:frames
    img = snapshot(cam);
    face = img(100:200, 150:250, :); % Hardcoded ROI (forehead area)
    green_channel(k) = mean(mean(face(:, :, 2))); % Green channel average
    imshow(img);
    drawnow;
end
clear cam;

% Signal processing
Fs = 30; % Approximate frame rate
t = (0:frames-1)/Fs;
y = detrend(green_channel); % Remove drift
Y = abs(fft(y));
f = (0:length(Y)-1)*Fs/length(Y);
bpm = f(Y == max(Y(1:floor(end/2)))) * 60;

% Plot results
figure;
subplot(2,1,1); plot(t, y); title('Green Channel Intensity (Detrended)');
xlabel('Time (s)'); ylabel('Intensity');
subplot(2,1,2); plot(f, Y); title(['Heart Rate Estimate: ', num2str(bpm), ' BPM']);
xlabel('Frequency (Hz)'); ylabel('Amplitude');
