#!/bin/bash

# Agave automatically writes these scheduler
# directives when you submit a job but we have to
# do it by hand when writing our test

#SBATCH -p development
#SBATCH -t 01:00:00
#SBATCH -n 16
#SBATCH -A iPlant-Collabs
#SBATCH -J test-clustergen
#SBATCH -o test-clustergen.o%j
#SBATCH -o test-clustergen.e%j

module load intel/15.0.2 perl/5.16.2
module load mummer/3.23

# A single script file, too small to bother with compression
#tar -xvf bin.tgz

# Extend paths
export PATH=$PATH:"$PWD/bin"

# Inputs
fasta="${PWD}/test/Marcellus_viral_contigs.fasta"

# Args
ARGS=""

# Args
coverage=80
identity=90

ARGS="${ARGS} -f ${fasta} -c ${coverage} -i ${identity}"

# Run the actual program
echo Cluster_genomes.pl ${ARGS}
Cluster_genomes.pl ${ARGS}

# Cleanup
rm -rf bin/