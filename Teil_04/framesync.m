function [payload, first, last, score] = framesync(bits, pre, post)

    bipolar = 2 * double(bits(:).') - 1;

    [first, score] = signalsync(bipolar, 2*double(pre)-1);

    afterPre = first + numel(pre);

    relative = signalsync(bipolar(afterPre:end), 2*double(post)-1);

    last = afterPre + relative - 1;

    payload = bits(afterPre:last-1);

end