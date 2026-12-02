#!/bin/bash -l
# Re-estimate all Pinel localizer first-level models (one array task per session):
# regenerate pinellocalizerDSGN.mat, then pinellocalizer, _GII, _ST, _noFAST, _FIR.
# Submit from a folder that contains pinel_firstlvl_logs/ :
#     mkdir -p pinel_firstlvl_logs
#     sbatch --export=ALL,WASABI_PUBLIC=/path/to/your/WASABI_public WASABI_pinel_firstlvl.sbatch
# Surface single-trial model only (after the normal run has regenerated the DSGNs):
#     sbatch --array=0-76 --export=ALL,WASABI_PUBLIC=...,JOB_MODE=gii_st WASABI_pinel_firstlvl.sbatch
# Check the session count first and set --array=0-(N-1):
#     WASABI_pinel_firstlvl_job(0) in MATLAB (expect 77 -> --array=0-76)

#SBATCH --job-name=wasabi_pinel_firstlvl
#SBATCH -o pinel_firstlvl_logs/pinel_%a.out
#SBATCH -e pinel_firstlvl_logs/pinel_%a.err
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem-per-cpu=64G
#SBATCH --account=DBIC
#SBATCH --partition=standard
#SBATCH --time=08:00:00
#SBATCH --mail-type=FAIL
#SBATCH --array=0-76
#SBATCH --requeue

SLURM_ARRAY_TASK_ID=${SLURM_ARRAY_TASK_ID:-0}
hostname; echo "array task ${SLURM_ARRAY_TASK_ID}"

# Your clone of WASABI_public on Discovery (override with --export=ALL,WASABI_PUBLIC=...)
WASABI_PUBLIC=${WASABI_PUBLIC:-$HOME/WASABI_public}
# all (default): regenerate DSGN + pinellocalizer/_GII/_ST/_noFAST/_FIR;  gii_st: only _GII_ST
JOB_MODE=${JOB_MODE:-all}
# Patched canlab_spm_contrast_job_luka.m (kept outside software/ so it is not pulled in by genpath)
PATCHES=/dartfs-hpc/rc/lab/C/CANlab/labdata/projects/WASABI/software_patches

module load matlab/r2022a

# Path order matters: addpath prepends, so the folders added LAST win. The repo's
# scripts/fMRI/firstlvl must shadow the old generateDSGN.m in WASABI/software, and the
# patch folder must shadow CanlabPrivate's canlab_spm_contrast_job_luka.m.
matlab -nodisplay -nodesktop -r "try; \
 addpath(genpath('/dartfs-hpc/rc/lab/C/CANlab/modules/spm12')); \
 addpath(genpath('/dartfs-hpc/rc/lab/C/CANlab/labdata/projects/WASABI/software')); \
 addpath('${PATCHES}'); \
 addpath('${WASABI_PUBLIC}/scripts/fMRI/firstlvl'); \
 WASABI_pinel_firstlvl_job(${SLURM_ARRAY_TASK_ID}+1, 'mode', '${JOB_MODE}'); \
 catch ME; disp(getReport(ME,'extended')); exit(1); end; exit(0);"
