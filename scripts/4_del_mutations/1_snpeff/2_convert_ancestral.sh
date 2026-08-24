#!/bin/bash
#SBATCH --account=fair_share
#SBATCH --mem=8000
#SBATCH --job-name=conver_anc
#SBATCH --nodes=2
#SBATCH --error=log/convert_aa.err
#SBATCH --output=log/convert_aa.out
#SBATCH --mail-type=END
#SBATCH --mail-user=rebecca.chen@uni-bielefeld.de
# launch with: sbatch scripts/4_del_mutations/1_snpeff/2_convert_ancestral.sh

# extract snp_pos_and_alleles
grep -v "^##" output/processed/snps/ltet_female_ann_output.vcf | 
    cut -f 1,2,4,5 | gzip > output/processed/snps/ltet_snps_female_ann_output.vcf.gz

# anc alleles

Rscript --vanilla scripts/4_del_mutations/1_snpeff/ancient_alleles_assignment.R 2> log/r_ancestral_ref.log 1> log/r_ancestral_ref.log

# remove string ids
cat output/processed/snps/ltet_female_ann_output.vcf | sed 's/\/vol\/cluster-data\/rchen\/git\/ms_female_ltet\/output\/processed\///g' | sed 's/.sorted.bam//g' | sed 's/;HRSCAF=/__HRSCAF_/' | gzip > output/processed/snps/ltet_snps_filtered_females_cleannames.vcf.gz

# clean scaf names in bed
cat output/processed/snps/anc_allele_assignment_females.bed | sed 's/;HRSCAF=/__HRSCAF_/' > output/processed/snps/anc_allele_assignment_cleanname_females.bed

# pack_aa_bed
bgzip output/processed/snps/anc_allele_assignment_cleanname_females.bed
tabix -s 1 -b 2 -e 3 output/processed/snps/anc_allele_assignment_cleanname_females.bed.gz

# annotate_vcf
zcat output/processed/snps/ltet_snps_filtered_females_cleannames.vcf.gz | \
      vcf-annotate -a output/processed/snps/anc_allele_assignment_cleanname_females.bed.gz \
        -d key=INFO,ID=AA,Number=1,Type=String,Description='Ancestral Allele' \
        -c CHROM,FROM,TO,INFO/AA > output/processed/snps/ltet_filtered_ann_aa_females.vcf

# do the next step in the snakefile file
# convert_vcf_alleles -> do this in container
#/usr/bin/singularity shell --bind /vol/cluster-data/rchen/git/ms_female_ltet /vol/cluster-data/rchen/git/genetic_load_ltet/scripts/snpeff/1_ancestral_as_reference/workflow/containers/jvarkit_1b2aedf24.sif
#/usr/bin/apptainer shell -u --overlay /vol/cluster-data/rchen/git/ms_female_ltet:ro --bind /vol/cluster-data/rchen/git/ms_female_ltet /vol/cluster-data/rchen/git/genetic_load_ltet/scripts/snpeff/1_ancestral_as_reference/workflow/containers/cactus_v2.5.1.sif

#java -jar /opt/jvarkit/dist/jvarkit.jar \
#      vcffilterjdk \
#      -f /vol/cluster-data/rchen/git/genetic_load_ltet/scripts/snpeff/1_ancestral_as_reference/workflow/containers/script.js data/genomic/genomes/processeddata/processed/annotated/ltet_filtered_ann_aa_chick.vcf | \
#      bgzip > data/genomic/genomes/processed/ltet_filtered_ann_aa_chick.vcf_wrongscaf.gz

#singularity pull docker://lindenb/jvarkit:1e09f06d4c05e5a148
#singularity run --bind /home/nioo/rebeccash/PhD_grouse/ms_purging_grouse jvarkit_1e09f06d4c05e5a148.sif \
#    java -jar /opt/jvarkit/dist/jvarkit.jar \
#    vcffilterjdk \
#    -f scripts/2_snpeff/script.js data/genomic/genomes/processed/ltet_filtered_ann_aa_chick.vcf | bgzip > data/genomic/genomes/processed/ltet_filtered_ann_aa_chick_wrongscaf.vcf.gz

# revert_scaf_name
zcat output/processed/snps/ltet_filtered_ann_aa_females.vcf_wrongscaf.gz | sed 's/__HRSCAF_/;HRSCAF=/' | bgzip > output/processed/snps/ltet_filtered_ann_aa_females_correct.vcf.gz

# index_aa_vcf


#tabix -p vcf output/processed/snps/ltet_filtered_ann_aa_females_correct.vcf.gz