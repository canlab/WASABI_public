function WASABI_pinel_firstlvl_job(idx, varargin)
% WASABI_pinel_firstlvl_job  Regenerate the Pinel localizer DSGN for one session and re-estimate its first-level models.
%
% Usage:
% ::
%
%     WASABI_pinel_firstlvl_job(idx)                 % one SLURM array task: idx = SLURM_ARRAY_TASK_ID + 1
%     WASABI_pinel_firstlvl_job(0)                   % list the sessions (and how many) without doing anything
%     WASABI_pinel_firstlvl_job(idx, 'estimate', false)   % regenerate the DSGN only
%
% For session number idx (sessions sorted by path), this:
%   1. gunzips the MNI and fsLR (91k) Pinel BOLD files if no uncompressed copy exists
%      (SPM reads .nii only; the _GII model needs the fsLR .nii),
%   2. checks that the right copies of generateDSGN / generate_regressors /
%      canlab_spm_contrast_job_luka are first on the path,
%   3. regenerates the DSGN with generateDSGN (fixed onsets/durations, Fixation dropped,
%      48 contrasts) -> <session>/func/firstlvl/pinellocalizer/pinellocalizerDSGN.mat,
%   4. runs run_WASABI_firstlvl_DSGN, which estimates pinellocalizer, _GII, _ST, _noFAST
%      and _FIR with 'overwrite'.
%
% Inputs:
%   idx        - session index (1..N); 0 prints the session list.
% Optional name/value:
%   'root'     - WASABI derivatives folder.
%                Default '/dartfs-hpc/rc/lab/C/CANlab/labdata/data/WASABI/derivatives'
%   'estimate' - true (default) to run run_WASABI_firstlvl_DSGN after generating the DSGN.
%   'checkpath'- true (default) to error if stale copies of the DSGN/contrast code are first on the path.
%
% Examples:
% ::
%
%     % On Discovery, after adding SPM, the WASABI software folder, the contrast-job patch
%     % folder and this repo's scripts/fMRI/firstlvl folder to the path (see
%     % WASABI_pinel_firstlvl.sbatch):
%     WASABI_pinel_firstlvl_job(0)       % should list 77 sessions
%     WASABI_pinel_firstlvl_job(1)       % first session, all five models
%
% Author: Michael Sun / Claude, 2026-12-01 (Pinel onset/duration fix re-estimation)

p = inputParser;
p.addRequired('idx', @(x) isnumeric(x) && isscalar(x) && x >= 0);
p.addParameter('root', '/dartfs-hpc/rc/lab/C/CANlab/labdata/data/WASABI/derivatives', @ischar);
p.addParameter('estimate', true, @islogical);
p.addParameter('checkpath', true, @islogical);
p.parse(idx, varargin{:});
root = p.Results.root;

firstlvl_derivdir = fullfile(root, 'canlab_firstlvl');
fmriprep_derivdir = fullfile(root, 'fmriprep');
mni = '_space-MNI152NLin2009cAsym_desc-preproc_bold.nii';
gii = '_space-fsLR_den-91k_bold.nii';

% ---- session list (deterministic: sorted unique session func folders) ----
runs = dir(fullfile(firstlvl_derivdir, 'sub-*', 'ses-*', 'func', 'run-*', ['*task-pinellocalizer*', mni, '*']));
sesdirs = unique(cellfun(@fileparts, {runs.folder}, 'UniformOutput', false));   % .../ses-XX/func
fprintf('%d Pinel sessions found under %s\n', numel(sesdirs), firstlvl_derivdir);
if idx == 0
    lst = [num2cell(1:numel(sesdirs)); sesdirs(:)'];
    fprintf('  %3d  %s\n', lst{:});
    return
end
if idx > numel(sesdirs)
    fprintf('Index %d > %d sessions; nothing to do.\n', idx, numel(sesdirs));
    return
end
sesdir = sesdirs{idx};
fprintf('[%s] session %d/%d: %s\n', datestr(now), idx, numel(sesdirs), sesdir);

% ---- path check: the repo versions (not old copies in WASABI/software) must win ----
if p.Results.checkpath
    must = {'generateDSGN', 'scripts/fMRI/firstlvl'; 'generate_regressors', 'scripts/fMRI/firstlvl'; ...
            'generate_contrasts', 'scripts/fMRI/firstlvl'; 'canlab_spm_contrast_job_luka', 'software_patches'};
    for k = 1:size(must, 1)
        w = strrep(which(must{k, 1}), '\', '/');
        fprintf('  which %-30s -> %s\n', must{k, 1}, w);
        if ~contains(w, must{k, 2})
            error('WASABI_pinel_firstlvl_job:path', ...
                '%s resolves to "%s", expected a copy under "%s". Fix the path order (see WASABI_pinel_firstlvl.sbatch).', ...
                must{k, 1}, w, must{k, 2});
        end
    end
end

% ---- 1. gunzip MNI + fsLR BOLD where needed ----
for g = [dir(fullfile(sesdir, 'run-*', ['*task-pinellocalizer*', mni, '.gz'])); ...
         dir(fullfile(sesdir, 'run-*', ['*task-pinellocalizer*', gii, '.gz']))]'
    gz = fullfile(g.folder, g.name);
    if ~isfile(erase(gz, '.gz'))
        fprintf('  gunzip %s\n', gz);
        gunzip(gz);
    end
end

% ---- 2. regenerate the DSGN ----
funcs = dir(fullfile(sesdir, 'run-*', ['*task-pinellocalizer*', mni]));
assert(~isempty(funcs), 'No uncompressed Pinel MNI BOLD in %s', sesdir);
DSGN = generateDSGN(funcs, firstlvl_derivdir, fmriprep_derivdir, 'pinellocalizer', 'CANlab', 0);

% sanity checks on what will be modelled
for r = 1:numel(DSGN.conditions)
    c = DSGN.conditions{r};
    fprintf('  run %d: %d conditions: %s\n', r, numel(c), strjoin(c, ', '));
    assert(~any(contains(c, 'Fixation')), 'Fixation should have been dropped');
    if numel(c) ~= 10
        warning('WASABI_pinel_firstlvl_job:nconds', 'Run %d has %d conditions (expected 10 Pinel trial types).', r, numel(c));
    end
end
fprintf('  %d contrasts defined\n', numel(DSGN.contrasts));

% ---- 3. estimate pinellocalizer, _GII, _ST, _noFAST, _FIR ----
if p.Results.estimate
    run_WASABI_firstlvl_DSGN(DSGN);
end
fprintf('[%s] done: %s\n', datestr(now), sesdir);
end
