function [condition_names, onsets, durations, pmods] = generate_regressors(func_fname, events_fname, noise_fname, mdl_path, varargin)
    % GENERATE_REGRESSORS Generate regressors for first-level modeling in SPM.
    %
    % This function generates regressors for specified tasks in BIDS datasets.
    % One condition is created per unique trial_type in the events file, plus
    % one condition per trial_type for every custom onset/duration pair.
    %
    % Usage:
    %   [condition_names, onsets, durations, pmods] = generate_regressors(func_fname, events_fname, noise_fname, mdl_path, varargin)
    %
    % Inputs:
    %   func_fname   - Path to the preprocessed functional image
    %   events_fname - Path (wildcards allowed) to the BIDS *_events.tsv
    %   noise_fname  - Path to the fMRIPrep confounds .tsv
    %   mdl_path     - Model path where outputs will be saved
    %
    % Optional Key-Value Pairs:
    %   'ons_dur'            - Cell array of {onset_col, duration_col} pairs in
    %                          ADDITION to the default {'onset','duration'} pair,
    %                          e.g. {{'ttl_2','ttl_3-ttl_2'}, {'ttl_1','ttl_4-ttl_1'}}.
    %                          The default pair is always used exactly once, so it
    %                          never needs to be listed here. Default: {}
    %   'drop_trial_types'   - Cell array of trial_type values to exclude from
    %                          modelling (e.g. {'Fixation'}). Default: {}
    %   'psychopy_durations' - If true and the events file has a
    %                          'duration_psychopy' column, use it as the duration
    %                          of the default pair. Biopac-derived durations of
    %                          Pinel audio trials span the full SOA rather than the
    %                          stimulus and are therefore inflated. Only rows whose
    %                          trialtype_psychopy matches trial_type are replaced,
    %                          because the psychopy columns were attached by row
    %                          position and can slip. Default: false (generateDSGN
    %                          turns it on for pinellocalizer only; other tasks log
    %                          psychopy events with different definitions).
    %
    % Outputs:
    %   condition_names - Names of the conditions used for modeling
    %   onsets          - Cell array of onset vectors (one per condition)
    %   durations       - Cell array of duration vectors (one per condition)
    %   pmods           - Parametric modulators, if any
    %
    % Example:
    %   [conds, ons, durs] = generate_regressors(func, '/path/*_events.tsv', confounds, '/path/to/model/', 'drop_trial_types', {'Fixation'});
    %
    % Author: Michael Sun, Ph.D.
    % Date: 10/24/2023

    % Housekeeping
    p = inputParser;
    addRequired(p, 'func_fname', @ischar);
    addRequired(p, 'events_fname', @ischar);
    addRequired(p, 'noise_fname', @ischar);
    addRequired(p, 'mdl_path', @ischar);
    addParameter(p, 'ons_dur', {}, @(x) iscell(x) && all(cellfun(@(y) iscell(y) && numel(y) == 2, x)));
    addParameter(p, 'drop_trial_types', {}, @(x) iscellstr(x) || isstring(x));
    addParameter(p, 'psychopy_durations', false, @islogical);
    parse(p, func_fname, events_fname, noise_fname, mdl_path, varargin{:});

    [sub, ses, run, ~] = getBIDSSubSesRunTask(mdl_path);

    %% 0. Import events
    events_file = dir(events_fname);
    if isempty(events_file)
        error('generate_regressors:noEvents', 'No events file found matching %s', events_fname);
    elseif numel(events_file) > 1
        error('generate_regressors:ambiguousEvents', 'More than one events file matches %s', events_fname);
    end
    events_dat = readtable(fullfile(events_file.folder, events_file.name), ...
        'FileType', 'text', 'Delimiter', '\t', 'TreatAsMissing', {'n/a', 'NaN'});

    % Biopac-derived audio durations span the whole SOA; prefer the psychopy-logged stimulus duration.
    if p.Results.psychopy_durations && ismember('duration_psychopy', events_dat.Properties.VariableNames)
        dur_psy = events_dat.duration_psychopy;
        if iscell(dur_psy), dur_psy = str2double(dur_psy); end
        use = ~isnan(dur_psy);
        if ismember('trialtype_psychopy', events_dat.Properties.VariableNames)
            % psychopy columns were attached by row position; only trust rows whose labels agree
            use = use & strcmp(strtrim(string(events_dat.trialtype_psychopy)), strtrim(string(events_dat.trial_type)));
        end
        events_dat.duration(use) = dur_psy(use);
        fprintf('generate_regressors: using duration_psychopy for %d/%d events.\n', nnz(use), height(events_dat));
    end

    % Exclude requested trial types (e.g. Fixation) and events without a valid onset.
    drop = ismember(string(events_dat.trial_type), string(p.Results.drop_trial_types)) | isnan(events_dat.onset);
    events_dat(drop, :) = [];

    %% 1. Build the onset/duration column pairs: default pair exactly once, then any custom pairs.
    ons_dur = [{{'onset', 'duration'}}, p.Results.ons_dur(:)'];
    [~, keep] = unique(cellfun(@(c) strjoin(c, '|'), ons_dur, 'UniformOutput', false), 'stable');
    ons_dur = ons_dur(keep);

    valid = true(1, numel(ons_dur));
    for i = 1:numel(ons_dur)
        if ~ismember(ons_dur{i}{1}, events_dat.Properties.VariableNames)
            if i == 1
                error('generate_regressors:noOnset', 'The events file has no onset column.');
            end
            warning('The onset column specified: %s does not exist in the events data. Skipping this regressor.', ons_dur{i}{1});
            valid(i) = false;
        elseif ~ismember(ons_dur{i}{2}, events_dat.Properties.VariableNames)
            % Duration column does not exist, so we need to create it
            warning('The duration column specified: %s does not exist in the events data. Attempting to compute it mathematically.', ons_dur{i}{2});
            try
                events_dat.(ons_dur{i}{2}) = calculate_duration_from_expression(ons_dur{i}{2}, events_dat);
            catch ME
                warning('Error calculating duration: %s. Skipping this regressor.', ME.message);
                valid(i) = false;
            end
        end
    end
    ons_dur = ons_dur(valid);

    %% 2. Set Conditions/Regressors in accordance to the _events.tsv file.
    % One struct per trial_type, with fields:
    %   name: {{'trial_type1'}}, onset: {{[1 2 3 4 ...]}}, duration: {{[1 1 1 1 ...]}}
    trial_types = cellstr(string(events_dat.trial_type));
    unique_conditions = unique(trial_types);
    conditions_struct = struct;
    for i = 1:length(unique_conditions)
        condition_name = matlab.lang.makeValidName(unique_conditions{i});
        conditions_struct.(condition_name) = struct('name', {{condition_name}}, 'onset', {{[]}}, 'duration', {{[]}});
    end

    %% 3. Fill-out the SPM style design-obj
    numberOfTrials = height(events_dat);
    display([sub, ses, run])
    disp(numberOfTrials)
    n_default = 0;   % events written through the default onset/duration pair
    for trial = 1:numberOfTrials
        for i = 1:numel(ons_dur)
            this_onset = events_dat.(ons_dur{i}{1})(trial);
            this_dur = events_dat.(ons_dur{i}{2})(trial);
            if ~isnan(this_onset) && ~isnan(this_dur)
                % For custom onsets and durations, a valid onset and duration must exist for that trial.
                if ~strcmpi(ons_dur{i}{1}, 'onset')
                    condition_name = [matlab.lang.makeValidName(trial_types{trial}), '_', ons_dur{i}{1}]; % New, separate name.
                    if ~isfield(conditions_struct, condition_name)
                        conditions_struct.(condition_name) = struct('name', {{condition_name}}, 'onset', {{[]}}, 'duration', {{[]}});
                    end
                else
                    condition_name = matlab.lang.makeValidName(trial_types{trial});
                    n_default = n_default + 1;
                end
                conditions_struct.(condition_name).onset{1} = [conditions_struct.(condition_name).onset{1}, this_onset];
                conditions_struct.(condition_name).duration{1} = [conditions_struct.(condition_name).duration{1}, this_dur];
            end
        end
    end

    % Sanity checks: catch doubled, mis-timed or dropped events before they reach SPM.
    n_expected = sum(~isnan(events_dat.onset) & ~isnan(events_dat.duration));
    validate_regressors(conditions_struct, events_dat, n_default, n_expected);

    % Purge any conditions that don't have any onsets
    condition_names = fieldnames(conditions_struct);
    for i = 1:length(condition_names)
        fieldName = condition_names{i};
        if isempty(conditions_struct.(fieldName).onset{1})
            conditions_struct = rmfield(conditions_struct, fieldName);
        end
    end

    %% 4. Save condition structs
    condition_names = fieldnames(conditions_struct);
    onsets = {};
    durations = {};
    for i = 1:length(condition_names)
        condition_name = condition_names{i};
        tempStruct = conditions_struct.(condition_name);
        onsets{i} = tempStruct.onset{1};
        durations{i} = tempStruct.duration{1};
        save(fullfile(mdl_path, [condition_name, '.mat']), '-struct', 'tempStruct');
    end

    %% 5. create noise vector design
    % Input noise regressor options into noiseopts if desired.
    [R, R_hdr, n_spikes, n_spike_pct] = create_noise_regressors(func_fname, noise_fname);
    save(fullfile(mdl_path, 'noise_model.mat'), 'R', 'R_hdr', 'n_spikes', 'n_spike_pct');

    %% 6. Export noise plots
    export_noise_plots(func_fname, R, R_hdr);

    %% 7. PMods
    % Configure pmods
    pmods = {};
    % pmods={'intensity', 'valence', 'comfort'};

end


%% Helper Functions:
function validate_regressors(conditions_struct, events_dat, n_default, n_expected)
    % Errors on malformed regressors; warns on timing oddities.
    if n_default ~= n_expected
        error('generate_regressors:eventCount', ...
            'Default onset/duration pair produced %d events but the events file has %d valid events.', n_default, n_expected);
    end

    fn = fieldnames(conditions_struct);
    for i = 1:numel(fn)
        o = conditions_struct.(fn{i}).onset{1};
        d = conditions_struct.(fn{i}).duration{1};
        if numel(unique(o)) ~= numel(o)
            error('generate_regressors:duplicateOnsets', 'Condition %s has repeated onsets (%d events, %d unique).', fn{i}, numel(o), numel(unique(o)));
        end
        if any(o < 0)
            error('generate_regressors:negativeOnset', 'Condition %s has negative onsets (min %.2f s).', fn{i}, min(o));
        end
        if any(d <= 0)
            error('generate_regressors:badDuration', 'Condition %s has non-positive durations.', fn{i});
        end
    end

    if any(diff(events_dat.onset) <= 0)
        warning('generate_regressors:nonMonotonic', 'Onsets are not strictly increasing in file order; check the event timing for this run.');
    end
end

function export_noise_plots(func_fname, R, R_hdr)
    % This function assumes that R is a matrix with noise regressor
    % values and R_hdr is a cell array of the noise regressor names.

    % Define motion-related regressor names
    motion_keywords = {'trans', 'rot', 'dvars', 'framewise_displacement', 'rmsd', 'motion'};
    spike_keywords = {'spike'};

    % Find indices of motion-related and nuisance regressors
    motion_reg_indices = contains(R_hdr, motion_keywords);
    spike_reg_indices = contains(R_hdr, spike_keywords);
    nuisance_reg_indices = ~motion_reg_indices & ~spike_reg_indices;

    % Plot nuisance regressors
    figure;
    plot(R(:, nuisance_reg_indices));
    legend(R_hdr(nuisance_reg_indices), 'Interpreter', 'none');
    title('Nuisance regressors');
    fig = gcf;
    exportgraphics(fig, fullfile(fileparts(func_fname), '_nuisance_regressor_plot.png'));
    savefig(fullfile(fileparts(func_fname), '_nuisance_regressor_plot.fig'));

    % Plot motion regressors
    figure;
    plot(R(:, motion_reg_indices));
    legend(R_hdr(motion_reg_indices), 'Interpreter', 'none');
    title('Movement regressors');
    fig = gcf;
    exportgraphics(fig, fullfile(fileparts(func_fname), '_movement_regressor_plot.png'));
    savefig(fullfile(fileparts(func_fname), '_movement_regressor_plot.fig'));

    close all;
end

function result = calculate_duration_from_expression(expression, events_dat)
    % This function calculates a new duration column based on an expression
    % like 'col1^col2'. It supports +, -, *, /, and ^ operators.

    % Define a regular expression to match operands and operators
    % This pattern matches words (column names) and the operators +, -, *, /, and ^
    pattern = '(?<operand1>\w+)(?<operator>[+\-*/^])(?<operand2>\w+)';

    % Match the expression against the pattern
    tokens = regexp(expression, pattern, 'names');

    if isempty(tokens)
        error('The expression does not match the expected format (operand1 operator operand2).');
    end

    % Extract the operands and operator from the tokens
    operand1 = tokens.operand1;
    operator = tokens.operator;
    operand2 = tokens.operand2;

    % Check if the operands exist as columns
    if ~ismember(operand1, events_dat.Properties.VariableNames)
        error(['The column ' operand1 ' does not exist in the events data.']);
    end
    if ~ismember(operand2, events_dat.Properties.VariableNames)
        error(['The column ' operand2 ' does not exist in the events data.']);
    end

    % Perform the operation
    switch operator
        case '+'
            result = events_dat.(operand1) + events_dat.(operand2);
        case '-'
            result = events_dat.(operand1) - events_dat.(operand2);
        case '*'
            result = events_dat.(operand1) .* events_dat.(operand2);
        case '/'
            result = events_dat.(operand1) ./ events_dat.(operand2);
        case '^'
            result = events_dat.(operand1) .^ events_dat.(operand2);
        otherwise
            error(['The operator ' operator ' is not supported.']);
    end
end
