#!/bin/bash
#SBATCH -N 1
#SBATCH -n 1
#SBATCH --time=6:00:00
#SBATCH --mem=16G
#SBATCH -J min
#SBATCH -p redwood
#SBATCH --gres=gpu:1
#SBATCH --nodelist=d4050,d4051 
#SBATCH -o min_%j.out


module load cuda/12.8.0
source /home/r.gallenstein/miniconda3/bin/activate /home/r.gallenstein/miniconda3/envs/redwood

rep=$1

# Redirect output per run

echo "Starting min $rep "

#python submission
python minimization.py "$rep" 

