#!/bin/bash
#SBATCH -N 1
#SBATCH -n 1
#SBATCH --time=1:00:00
#SBATCH --mem=16G
#SBATCH -J contacts
#SBATCH -p redwood
#SBATCH --gres=gpu:1
#SBATCH -o contacts.out

module load VMD/1.9.3

rep=1
total_runs=100

run_file="run_count.txt"

if [ ! -f "$run_file" ]; then
    echo 0 > "$run_file"
fi

base=/scratch/r.gallenstein/TACO/electrostatic_simulation/final_production/in/rep-$rep
pdb_file="/scratch/r.gallenstein/TACO/electrostatic_simulation/final_production/minconf.pdb"
traj_root="$base"

run=$(cat "$run_file")

if [ "$run" -lt "$total_runs" ]; then
    vmd -dispdev text -e contacts.tcl -args "$pdb_file" "$traj_root" "$run"

    next_run=$((run + 1))
    echo "$next_run" > "$run_file"

    sbatch --dependency=afterok:${SLURM_JOB_ID} "$0"
else
    echo "All runs done!"
fi

