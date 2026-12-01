function DSGN = generate_contrasts(task, DSGN)
    % GENERATE_CONTRASTS Generate SPM-style contrasts for different tasks in your study
    % 
    % Usage:
    %   [contrasts, contrastweights, contrastnames] = generate_contrasts(task)
    %
    % Inputs:
    %   task - A string representing the task name. E.g., 'bodymap', 'movemap', etc.
    %
    % Outputs:
    %   contrasts - A cell array of contrasts. Each contrast is a cell array of condition names.
    %   contrastweights - A cell array of contrast weights. Each set of weights is a vector.
    %   contrastnames - A cell array of contrast names. Each name is a string.
    %
    % Example:
    %   [contrasts, contrastweights, contrastnames] = generate_contrasts('bodymap');
    %
    % Author: Michael Sun, Ph.D.
    % Date: 10/24/2023

    DSGN.contrasts = {};
    DSGN.contrastweights = {};
    DSGN.contrastnames = {};
    DSGN.regmatching = 'regexp'; % regular experession mode to match keywords you provide in cell arrays below with beta regressor names stored in the SPM.Vbeta.descrip field of your first level SPM.mat file
    % DSGN.defaultsuffix = '\*bf\(1\)$'; % adds this suffix to each keyword, which is SPM parlance for 'convolved with basis function 1'.
    % DSGN.noscale = true; % default: false; if true, turn off scaling of contrasts to sum up to zero or one, not recommended if you have unequal amounts of run between subjects, unless you concatenate
    
    
    %% USER TODO:
    % Define the contrast information for each of your tasks
    task_contrasts = struct();
    
    % Examples below:
    % task_contrasts.bodymap = {
    %     {{'hot'}, 'avgHot', []}
    %     {{'warm'}, 'avgWarm', []}
    %     {{'imagine'}, 'avgImagine', []}
    %     % ... (other contrasts for bodymap)
    % };
    % 
    % task_contrasts.movemap = {
    %     {{'leftface'}, 'avgLeftface', []}
    %     {{'rightface'}, 'avgRightface', []}
    %     % ... (other contrasts for movemap)
    % };
    
    % ... (define contrasts for other tasks)

    
    % CONTRASTS
    
    % OPTIONAL FIELDS
    
    % flexible definition of contrasts - for more info
    % - help canlab_spm_contrast_job_luka
    % - https://github.com/canlab/CanlabCore/blob/master/CanlabCore/GLM_Batch_tools/canlab_glm_example_DSGN_setup.txt
    


    % Example: {{contrast}, 'contrastname', [contrast_matrix]}

%     task_contrasts.lukasStudy={
%             % Unmodulated Contrasts
%             {{'.*sucrose{1}\s[^x]'}, 'sucrose unmodulated', [1]}
%             {{'.*erythritol{1}\s[^x]'}, 'erythritol unmodulated', [1]}
%             {{'.*sucralose{1}\s[^x]'}, 'sucralose unmodulated', [1]}
%             {{'.*water{1}\s[^x]'}, 'water unmodulated', [1]}
%             {{{'.*sucrose{1}\s[^x]'} {'.*water{1}\s[^x]'}}, 'sucrose unmodulated vs water unmodulated', [1 -1]}
%             {{{'.*erythritol{1}\s[^x]'} {'.*water{1}\s[^x]'}}, 'erythritol unmodulated vs water unmodulated', [1 -1]}
%             {{{'.*sucralose{1}\s[^x]'} {'.*water{1}\s[^x]'}}, 'sucralose unmodulated vs water unmodulated', [1 -1]}
%             {{{'.*sucrose{1}\s[^x]'} {'.*sucralose{1}\s[^x]'}}, 'sucrose unmodulated vs sucralose unmodulated', [1 -1]}
%             {{{'.*sucrose{1}\s[^x]'} {'.*erythritol{1}\s[^x]'}}, 'sucrose unmodulated vs erythritol unmodulated', [1 -1]}
%             {{{'.*erythritol{1}\s[^x]'} {'.*sucralose{1}\s[^x]'}}, 'erythritol unmodulated vs sucralose unmodulated', [1 -1]}
%             % Modulated Contrasts
%             {{'.*liking_sucrose'}, 'sucrose modulated', [1]}
%             {{'.*liking_erythritol'}, 'erythritol modulated', [1]}
%             {{'.*liking_sucralose'}, 'sucralose modulated', [1]}
%             {{'.*liking_water'}, 'water modulated', [1]}
%             {{{'.*liking_sucrose'} {'.*liking_water'}}, 'sucrose modulated vs water modulated', [1 -1]}
%             {{{'.*liking_erythritol'} {'.*liking_water'}}, 'erythritol modulated vs water modulated', [1 -1]}
%             {{{'.*liking_sucralose'} {'.*liking_water'}}, 'sucralose modulated vs water modulated', [1 -1]}
%             {{{'.*liking_sucrose'} {'.*liking_sucralose'}}, 'sucrose modulated vs sucralose modulated', [1 -1]}
%             {{{'.*liking_sucrose'} {'.*liking_erythritol'}}, 'sucrose modulated vs erythritol modulated', [1 -1]}
%             {{{'.*liking_erythritol'} {'.*liking_sucralose'}}, 'erythritol modulated vs sucralose modulated', [1 -1]}
%         }


    switch task
        case 'bodymap'
            task_contrasts.bodymap={ 
                {{'.*hot'}, 'Hot', [1]} 
                {{'.*warm'}, 'Warm', [1]} 
                {{'.*imagine'}, 'Imagine', [1]}
                {{'.*imagcue'}, 'Imagine-Cue', [1]}
                {{'.*hot' '.*warm' '.*imagine'}, 'Sensation', [1 1 0]}
                {{'.*hot' '.*warm' '.*imagine'}, 'Aversion', [1 0 1]}
                {{{'.*hot'} {'.*warm'}}, 'HotvsWarm', [1 -1]}
                {{{'.*hot'} {'.*imagine'}}, 'HotvsImagine', [1 -1]}
                {{{'.*imagine'} {'.*warm'}}, 'ImaginevsWarm', [1 -1]}
                {{'.*hot' '.*warm' '.*imagine'}, 'HotU', [2 -1 -1]}
                {{'.*hot' '.*warm' '.*imagine'}, 'WarmU', [-1 2 -1]}
                {{'.*hot' '.*warm' '.*imagine'}, 'ImagineU', [-1 -1 2]}
                {{'.*hot' '.*warm' '.*imagine'}, 'SensationU', [1 1 -2]}
                {{'.*hot' '.*warm' '.*imagine'}, 'AversionU', [1 -2 1]}
            };
        case 'movemap'
            task_contrasts.movemap = { 
                {{'leftface.*'}, 'Leftface', [1]}
                {{'rightface.*'}, 'Rightface', [1]}
                {{'leftarm.*'}, 'Leftarm', [1]}
                {{'rightarm.*'}, 'Rightarm', [1]}
                {{'leftleg.*'}, 'Leftleg', [1]}
                {{'rightleg.*'}, 'Rightleg', [1]}
                {{'chest.*'}, 'Chest', [1]}
                {{'abdomen.*'} 'Abdomen', [1]}
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'leftfaceU', [7 -1 -1 -1 -1 -1 -1 -1]}        
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'rightfaceU', [-1 7 -1 -1 -1 -1 -1 -1]}
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'leftarmU', [-1 -1 7 -1 -1 -1 -1 -1]}
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'rightarmU', [-1 -1 -1 7 -1 -1 -1 -1]}
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'leftlegU', [-1 -1 -1 -1 7 -1 -1 -1]}
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'rightlegU', [-1 -1 -1 -1 -1 7 -1 -1]}
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'chestU', [-1 -1 -1 -1 -1 -1 7 -1]}
                {{'leftface.*' 'rightface.*' 'leftarm.*' 'rightarm.*' 'leftleg.*' 'rightleg.*' 'chest.*' 'abdomen.*'}, 'abdomenU', [-1 -1 -1 -1 -1 -1 -1 7]}
                {{{'left.*'} {'right.*'}}, 'L_v_R Move', [1 -1]}
            };
        case 'acceptmap'
            task_contrasts.acceptmap = { 
                {{'.*heat_start'}, 'avgHeat', [1]}
                {{{'(?<!leftface_)heat_start'} {'leftface_heat_start'}}, 'LFvO', [1, -1]}
            };
        case 'distractmap'
            task_contrasts.distractmap = { 
                {{'.*back.*'}, 'avg_'}
                {{'.*_ttl_1'}, 'avgStim'}
                {{'.*1back.*'}, 'avg1back'}
                {{'.*2back.*'}, 'avg2back'}
                {{['[Rr]est_[Ss]tim']}, ''}
            

                {{{'.*back_stim_ttl_1'}, {'.*nback_prestim'}}, 'nback_postvprestim', [1]}
                {{'.*nback_prestim'}, 'avg_nback_prestim', [1]}
                % {{'.*_nostim[Bb]lock'}, 'avg_nostimblock', [1]}
                
                {{'.*rightface'}, 'avgRightface', [1]} 
            };


                        % Older versions:
                    contrasts{1} = {{'oneback_noheat'}};      contrastnames{1} = 'avg_1back_noheat';
                    contrasts{2} = {{'twoback_noheat'}};     contrastnames{2} = 'avg_2back_noheat';
                    contrasts{3} = {{'oneback_heat'}};      contrastnames{3} = 'avg_1back_heat';
                    contrasts{4} = {{'twoback_heat'}};     contrastnames{4} = 'avg_2back_heat';
                    
                    contrasts{5} = {{'twoback_noheat'} {'oneback_noheat'}};  contrastnames{5} = '2v1back_noheat';
                    contrasts{6} = {{'twoback_heat'} {'oneback_heat'}};  contrastnames{6} = '2v1back_heat';
            
                    contrasts{7} = {{'twoback_heat'} {'twoback_noheat'}};  contrastnames{7} = '2back_heat_v_noheat';
                    contrasts{8} = {{'oneback_heat'} {'oneback_noheat'}};  contrastnames{8} = '1back_heat_v_noheat';
                    
            %         contrasts{} = {{'oneback_noheat_exp'}{'oneback_noheat_control'}}; contrastnames{}='1back_bodysites';
            %         contrasts{} = {{'twoback_noheat_exp'}{'twoback_noheat_control'}}; contrastnames{}='2back_bodysites';
            % 
            %         contrasts{} = {{'oneback_heat_exp'}{'oneback_noheat_exp'}}; contrastnames{}='1back_bodysites';
            %         contrasts{} = {{'twoback_heat_exp'}{'twoback_noheat_exp'}}; contrastnames{}='2back_bodysites';
            % 
            %         contrasts{} = {{'twoback_noheat_exp'}{'oneback_noheat_exp'}}; contrastnames{}='2v1_exp_nh';
            %         contrasts{} = {{'twoback_heat_exp'}{'oneback_heat_exp'}}; contrastnames{}='2v1_exp_h';
            %         contrasts{} = {{'twoback_noheat_control'}{'oneback_noheat_control'}}; contrastnames{}='2v1_control_nh';
            %         contrasts{} = {{'twoback_heat_control'}{'oneback_heat_control'}}; contrastnames{}='2v1_control_h';

            % v3.0.0
            %         contrasts{1} = {{'rest_noheat'}};      contrastnames{1} = 'avg_rest_noheat';
            %         contrasts{2} = {{'twoback_noheat'}};     contrastnames{2} = 'avg_2back_noheat';
            %         contrasts{3} = {{'rest_heat'}};      contrastnames{3} = 'avg_rest_heat';
            %         contrasts{4} = {{'twoback_heat'}};     contrastnames{4} = 'avg_2back_heat';
            %         
            %         contrasts{5} = {{'twoback_noheat'} {'rest_noheat'}};  contrastnames{5} = '2backvrest_noheat';
            %         contrasts{6} = {{'twoback_heat'} {'rest_heat'}};  contrastnames{6} = '2backvrest_heat';
            % 
            %         contrasts{7} = {{'twoback_heat'} {'twoback_noheat'}};  contrastnames{7} = '2back_heat_v_noheat';
            %         contrasts{8} = {{'rest_heat'} {'rest_noheat'}};  contrastnames{8} = 'rest_heat_v_noheat';

        case 'pinellocalizer'
            % Specified BY CONDITION NAME as positive / negative sets (see
            % pinellocalizer_contrasts at the bottom of this file), never by
            % weight-vector position. Condition names are the trial_type
            % labels generate_regressors writes (Fixation is dropped upstream).
            task_contrasts.pinellocalizer = pinellocalizer_contrasts();

    end



    if isempty(fieldnames(task_contrasts))
        error('No tasks defined, please define your tasks first to generate contrasts.');
    end


    % Check if the task is defined in the contrast information
    if isfield(task_contrasts, task)
        task_data = task_contrasts.(task);
        num_contrasts = size(task_data, 1);

        for i = 1:num_contrasts
            contrast_info = task_data{i};
            keywords = contrast_info{1};
            cname = contrast_info{2};
            if numel(contrast_info) >= 3
                cweights = contrast_info{3};
            else
                cweights = [];
            end

            % Each entry of "groups" is one condition group (a cell array of regexp
            % keywords); weights apply PER GROUP, in order. Accepted forms:
            %   {{'A'} {'B'}}          -> two groups (a difference when weights = [1 -1])
            %   {'A' 'B'}, weights 1   -> ONE group: average of everything matching A or B
            %   {'A' 'B' 'C'}, [2 -1 -1] -> a flat list with one weight per keyword is
            %                              read as one group per keyword (the intent of
            %                              the older bodymap/movemap entries).
            % Previously every entry was wrapped as contrast_info(1), which made a
            % multi-group entry ONE group of cell keywords, so only weights(1) was
            % ever applied and "A vs B" contrasts were computed as A+B.
            if all(cellfun(@ischar, keywords))
                if numel(cweights) > 1 && numel(cweights) == numel(keywords)
                    groups = cellfun(@(k) {k}, keywords, 'UniformOutput', false);
                else
                    groups = {keywords};
                end
            else
                groups = keywords;
            end

            if isempty(cweights)
                if numel(groups) == 2
                    cweights = [1 -1];
                else
                    cweights = ones(1, numel(groups));
                end
            end
            if numel(cweights) ~= numel(groups)
                error('generate_contrasts:weightCount', ...
                    'Contrast "%s" (task %s): %d weights for %d condition groups.', cname, task, numel(cweights), numel(groups));
            end

            DSGN.contrasts{end+1} = groups;
            DSGN.contrastnames{end+1} = cname;
            DSGN.contrastweights{end+1} = cweights(:)';
        end

        if numel(unique(DSGN.contrastnames)) ~= numel(DSGN.contrastnames)
            error('generate_contrasts:duplicateNames', 'Duplicate contrast names for task %s.', task);
        end
    else
        warning('Task not recognized: %s', task);
    end

    check_contrasts(DSGN, task);
end


function check_contrasts(DSGN, task)
    % Sanity-check the contrasts against the conditions that actually exist in
    % this DSGN (names of the regressors generate_regressors wrote). Warns when a
    % group matches no condition, or when a contrast would be all-zero.
    if ~isfield(DSGN, 'conditions') || isempty(DSGN.conditions) || isempty(DSGN.contrasts)
        return
    end
    conds = {};
    for r = 1:numel(DSGN.conditions)
        c = DSGN.conditions{r};
        if ischar(c), c = {c}; end
        conds = [conds; c(:)]; %#ok<AGROW>
    end
    conds = unique(conds);

    for k = 1:numel(DSGN.contrasts)
        groups = DSGN.contrasts{k};
        w = DSGN.contrastweights{k};
        vec = zeros(1, numel(conds));
        for g = 1:numel(groups)
            hit = false(1, numel(conds));
            for q = 1:numel(groups{g})
                hit = hit | ~cellfun('isempty', regexp(conds(:)', groups{g}{q}));
            end
            if ~any(hit)
                warning('generate_contrasts:noMatch', ...
                    '%s contrast "%s": group %d (%s) matches none of the conditions in this DSGN (%s).', ...
                    task, DSGN.contrastnames{k}, g, strjoin(groups{g}, ' | '), strjoin(conds', ', '));
            end
            vec(hit) = w(g);
        end
        if ~any(vec)
            warning('generate_contrasts:allZero', '%s contrast "%s" would be all-zero for this DSGN.', task, DSGN.contrastnames{k});
        end
    end
end


function C = pinellocalizer_contrasts()
    % Pinel localizer contrasts, specified by condition name.
    %
    % avg(name, set)         : mean of the conditions in set vs. baseline
    % dif(name, pos, neg)    : mean(pos) - mean(neg)
    % Every difference is "mean of positive conditions minus mean of negative
    % conditions": weights are +1 / -1 per SET and the contrast job scales each
    % side to sum to +/-1, so the result is balanced by construction (no
    % hand-tuned 1.25 / 1.5 weights, and nothing depends on vector position).
    %
    % Contrast numbers 1-36 keep the numbering/names of the original Pinel
    % DSGNs (con_0001 ... con_0036); 37+ are additions.
    %
    % Definition used for "content" conditions (matched across modalities):
    %   visual content = VisualRClick, VisualLClick, VisualLang, VisualComp
    %   audio  content = AudioRClick,  AudioLClick,  AudioLang,  AudioComp
    % Checkerboards (HorizChecker, VertChecker) are pure visual stimulation
    % with no audio counterpart and are handled separately.

    HC = 'HorizChecker';  VC = 'VertChecker';
    VR = 'VisualRClick';  VL = 'VisualLClick';  VLa = 'VisualLang';  VCo = 'VisualComp';
    AR = 'AudioRClick';   AL = 'AudioLClick';   ALa = 'AudioLang';   ACo = 'AudioComp';

    Chk  = {HC, VC};
    VMo  = {VR, VL};            AMo = {AR, AL};
    Mo   = [VMo, AMo];
    La   = {VLa, ALa};
    Co   = {VCo, ACo};
    VisC = [VMo, {VLa, VCo}];   % visual content
    AudC = [AMo, {ALa, ACo}];   % audio content
    VisAll = [Chk, VisC];       % everything presented visually, incl. checkerboards

    avg = @(nm, s) {s, nm, 1};
    dif = @(nm, pos, neg) {{pos, neg}, nm, [1 -1]};

    C = {
        % ---- averages against baseline (1-10 as in the original DSGNs) ----
        avg('CheckAvg',        Chk)
        avg('VisAvg',          VisAll)
        avg('AudAvg',          AudC)
        avg('RBtnAvg',         {VR, AR})
        avg('LBtnAvg',         {VL, AL})
        avg('CompAvg',         Co)
        avg('MotorAvg',        Mo)
        avg('LangAvg',         La)
        avg('HorizCheckerAvg', {HC})
        avg('VertCheckerAvg',  {VC})
        % ---- within-modality: motor / language / computation (11-18) ----
        dif('AMo_v_ALa',       AMo, {ALa})
        dif('ALa_v_AMo',       {ALa}, AMo)
        dif('ACo_v_ALa',       {ACo}, {ALa})
        dif('ALa_v_ACo',       {ALa}, {ACo})
        dif('VMo_v_VLa',       VMo, {VLa})
        dif('VLa_v_VMo',       {VLa}, VMo)
        dif('VCo_v_VLa',       {VCo}, {VLa})
        dif('VLa_v_VCo',       {VLa}, {VCo})
        % ---- modality: audio content vs visual content (19-20) ----
        dif('Aud_v_Vis',       AudC, VisC)
        dif('Vis_v_Aud',       VisC, AudC)
        % ---- hand (21-22) ----
        dif('RvLBtn',          {VR, AR}, {VL, AL})
        dif('LvRBtn',          {VL, AL}, {VR, AR})
        % ---- across modality: computation / motor / language (23-28) ----
        dif('Co_v_Mo',         Co, Mo)
        dif('Mo_v_Co',         Mo, Co)
        dif('Co_v_La',         Co, La)
        dif('La_v_Co',         La, Co)
        dif('Mo_v_La',         Mo, La)
        dif('La_v_Mo',         La, Mo)
        % ---- checkerboards (29-36) ----
        dif('HvVCheck',        {HC}, {VC})
        dif('VvHCheck',        {VC}, {HC})
        dif('Vis_v_Check',     VisC, Chk)
        dif('Check_v_Vis',     Chk, VisC)
        dif('VLang_v_Check',   {VLa}, Chk)
        dif('Check_v_VLang',   Chk, {VLa})
        dif('VCo_v_Check',     {VCo}, Chk)
        dif('Check_v_VCo',     Chk, {VCo})
        % ---- additions (37+) ----
        % remaining single-condition averages vs baseline
        avg('VisualRClickAvg', {VR})
        avg('VisualLClickAvg', {VL})
        avg('VisualLangAvg',   {VLa})
        avg('VisualCompAvg',   {VCo})
        avg('AudioRClickAvg',  {AR})
        avg('AudioLClickAvg',  {AL})
        avg('AudioLangAvg',    {ALa})
        avg('AudioCompAvg',    {ACo})
        % audio content vs EVERYTHING visual (incl. checkerboards)
        dif('Aud_v_VisAll',    AudC, VisAll)
        dif('VisAll_v_Aud',    VisAll, AudC)
        % visual motor vs checkerboard (completes 33-36 for VLa/VCo)
        dif('VMo_v_Check',     VMo, Chk)
        dif('Check_v_VMo',     Chk, VMo)
    };
end
