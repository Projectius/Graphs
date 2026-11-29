#!/bin/bash
# Запуск на кластере: sbatch job.sbatch
# Перед этим на кластере один раз: ./setup_galois.sh, а готовую папку graphs/gr скопируйте с домашнего ПК.
#SBATCH --job-name=galois-bc
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16      # поставьте число ядер узла
#SBATCH --exclusive
#SBATCH --time=02:00:00
#SBATCH --output=slurm-%j.out
##SBATCH --partition=...        # раскомментируйте и впишите раздел кластера

cd "$SLURM_SUBMIT_DIR"
# module load gcc cmake boost llvm   # если нужно (зависит от кластера)

export USE_SRUN=1
export THREADS=${THREADS:-"1 2 4 8 16"}
export SOURCES=${SOURCES:-1024}
export OUT=results_cluster/results.csv
./run_bc.sh
