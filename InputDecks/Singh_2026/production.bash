#!/bin/bash
#SBATCH -N 1
#SBATCH -n 1
#SBATCH --time=6:00:00
#SBATCH --mem=16G
#SBATCH -J elec
#SBATCH -p redwood
#SBATCH --gres=gpu:1
#SBATCH --nodelist=d4050,d4051 
#SBATCH -o elec_%j.out


module load cuda/12.8.0
source /home/r.gallenstein/miniconda3/bin/activate /home/r.gallenstein/miniconda3/envs/redwood

MAX_RUN=100
rep=$1
counter_file="num_file_$rep"

run=$(cat "$counter_file")

# Stop if finished
if [ "$run" -gt "$MAX_RUN" ]; then
    echo "Replicate $rep already complete"
    exit 0
fi

outdir="in/rep-${rep}"
mkdir -p "$outdir"

# Redirect output per run
exec > "$outdir/elec_${run}.out" 2>&1

echo "Starting replicate $rep, run $run"

#python submission
python production.py "$rep" "$run" 

status=$?
#this is to check for any failures in the jobs running
if [ $status -ne 0 ]; then
    echo "Run $run for replicate $rep FAILED (exit code $status)"
    exit 1
fi

echo "Finished replicate $rep, run $run"

next=$((run + 1))
echo "$next" > "$counter_file"

CURRENT_JOB_ID=$SLURM_JOB_ID

if [ "$next" -le "$MAX_RUN" ]; then
    echo "Submitting next run ($next) for replicate $rep after job $CURRENT_JOB_ID"
	sbatch --dependency=afterok:$CURRENT_JOB_ID production.bash $rep
else
    echo "Replicate $rep COMPLETE"
fi
