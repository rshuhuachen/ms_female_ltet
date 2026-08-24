#!/bin/bash
#SBATCH --account=fair_share
#SBATCH --mem=12000
#SBATCH --job-name=snpfilter
#SBATCH --nodes=1
#SBATCH --error=log/snpfilter.err
#SBATCH --output=log/snpfilter.out
#SBATCH --mail-type=END
#SBATCH --mail-user=rebecca.chen@uni-bielefeld.de
# launch with: sbatch scripts/1_genotyping/5_snpfilter.sh

VCF="output/processed/snps/ltet_female.vcf"

## filtering indels
minallele=2
maxallele=2

#total raw snps =  9,550,034 -> grep -v "#" output/processed/ltet_female.vcf| wc -l
## one liner filtering step

# make sure to change the paths where you have the unfiltered vcf file as well as the filtered one

vcftools --vcf $VCF --min-alleles 2 --max-alleles 2 --minDP 20 --max-missing 0.7 --max-meanDP 60 --minQ 30 --recode --stdout  > output/processed/snps/ltet_female_filtered.vcf
bgzip data/processed/snps/ltet_female_filtered.vcf
#6,528,014
