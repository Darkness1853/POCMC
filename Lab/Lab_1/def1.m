fs = 4410; 
melody = []; 
f = [262 392 392 0 440 392 349 0 262 392 392 392 440 392 349 0 262 392 392 392 440 392 349 330 0 330 330 294 349 330 0]; 
dur = [0.3 0.3 0.3 0.2 0.3 0.3 0.3 0.2 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.3 0.4 0.3 0.3 0.3 0.3 0.3 0.7]; 

for i = 1:length(f) 
    t = 0 : 1/fs : dur(i); 
    fun = 10 * sin(4 * pi * f(i) * t) .* exp(-t * 3); 
    melody = [melody, fun]; 
end 

[fr, a] = spectrum(melody, fs); 
figure; 
subplot(2, 1, 1); 
plot(fr, a); 
title('12) Спектр трактора'); 
xlabel('f, Гц'); 
ylabel('Амплитуда');
grid on; 

melody = melody / max(abs(melody)); 
sound(melody, fs); 

function [fr, a] = spectrum(melody, fs) 
    N = length(melody); 
    X = abs(fft(melody)); 
    a = X(1:floor(N/2)+1); 
    a = a / max(a); 
    fr = (0:floor(N/2)) * fs / N; 
end
