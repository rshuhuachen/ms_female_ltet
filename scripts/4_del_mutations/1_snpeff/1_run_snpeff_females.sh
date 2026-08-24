#!/bin/bash
#SBATCH --account=fair_share
#SBATCH --mem=8000
#SBATCH --job-name=snpef_females
#SBATCH --nodes=10
#SBATCH --error=log/snpef_females.err
#SBATCH --output=log/snpef_females.out
#SBATCH --mail-type=END
#SBATCH --mail-user=rebecca.chen@uni-bielefeld.de
# launch with: sbatch scripts/4_del_mutations/1_snpeff/1_run_snpeff_females.sh

java -Xmx8g -jar /vol/cluster-data/rchen/git/genetic_load_ltet/src/snpEff.jar ann -v \
  lyrurus_tetrix output/processed/snps/ltet_female_filtered.vcf \
  > output/processed/snps/ltet_female_ann_output.vcf
  



