function value = getSignalValue(signal)

try

    if isa(signal,'timeseries')
        value = signal.Data(end);
        return
    end

    if isnumeric(signal)
        value = signal(end);
        return
    end

    if isstruct(signal)

        if isfield(signal,'signals')

            if isfield(signal.signals,'values')

                value = signal.signals.values(end);

                return

            end

        end

    end

catch

end

value = NaN;

end

%[appendix]{"version":"1.0"}
%---
