function y = recordsound(fs, duration)

    % Set up the laptop microphone.
    inputID = audiodevinfo(1, 'MacBook Air Microphone (Core Audio)');
    recorder = audiorecorder(fs, 16, 1, inputID);

    % Record for the given duration and return the samples.
    record(recorder);
    pause(duration);
    stop(recorder);
    y = getaudiodata(recorder, 'double');

end
