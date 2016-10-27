#!/usr/bin/perl
use strict;
use autodie;
use Getopt::Long;
use Cwd;
my $h='';
my $fasta_file='';
my $th_id=95;
my $th_cover=80;
my $cmd='';
my $out='';
GetOptions ('help' => \$h, 'h' => \$h, 'f=s'=>\$fasta_file, 'i=i'=>\$th_id, 'c=i'=>\$th_cover);
if ($h==1 || $fasta_file eq ""){ # If asked for help or did not set up any argument
	print "# Script to cluster new contigs
# Arguments :
-f : input fasta file
-c : % of the sequence covered (default 80)
-i : % of identity (default 95)
e.g. -c 80% -i 95% -> look for sequences similar at 95% ANI on 80% or more of the shortest sequence\n";
	die "\n";
}
my $nucmer_path = "nucmer";

$fasta_file=~/(.*)\.f.+/;
my $root=$1;

my $mummer_file=$root."-nucmer.out";
my $mummer_file_out=$root."-nucmer.out.coords";
my $out_file=$root."_".$th_id."-".$th_cover.".clstr";
my $out_file_seeds=$root."_".$th_id."-".$th_cover."_seeds.fna";
if (-e $mummer_file_out){
	print " mummer already run, no need to do it again\n";
}
else{
	print "comparing the contigs with mummer -> $mummer_file_out\n";
	$cmd="$nucmer_path --coords --maxmatch --nooptimize $fasta_file $fasta_file -p $mummer_file";
	print "Running nucmer : $cmd\n";
	$out=`$cmd`;
	print "$out\n";
}


my %seq_len;
open my $fa,"<",$fasta_file;
my $c_c='';
while(<$fa>){
	chomp($_);
	if ($_=~/^>(.*)/){$c_c=$1;}
	else{$seq_len{$c_c}+=length($_);}
}
close $fa;


my $cover_result=$root."-cover.csv";
print "parsing $mummer_file_out -> $cover_result\n";
my %store;
my %check;
open my $tsv,"<",$mummer_file_out;
my $tag=0;
while(<$tsv>){
	chomp($_);
 	if ($_=~/^\=\=\=\=\=\=/){$tag=1}
 	elsif($tag==1){
 		my @tab=split(" ",$_);
 		if ($tab[11] eq $tab[12]){next;} # same genome
 		if ($tab[1]>$tab[0]){}
		else{
			my $temp=$tab[1];
			$tab[1]=$tab[0];
			$tab[0]=$temp;
		}
		if ($tab[4]>$tab[3]){}
		else{
			my $temp=$tab[4];
			$tab[4]=$tab[3];
			$tab[3]=$temp;
		}
		my $pcent=$tab[9];
		my $seed=$tab[11];
		my $seed_c=$tab[6];
		my $query=$tab[12];
		my $query_c=$tab[7];
		if ($seq_len{$tab[12]}>$seq_len{$tab[11]}){
			$seed=$tab[12];
			$seed_c=$tab[7];
			$query=$tab[11];
			$query_c=$tab[6];
		}
		$store{$query}{$seed}{"match"}+=$query_c*$pcent/100;
		$store{$query}{$seed}{"cover"}+=$query_c;
		print "##\n";
		print "$_\n";
		print "match between $query ($seq_len{$query}) to $seed ($seq_len{$seed}) => $store{$query}{$seed}{match} - $store{$query}{$seed}{cover}\n";
# 		<STDIN>;
	}
}
close $tsv;

my %store_seeds;
my %store_clustered;
foreach my $genome (sort {$seq_len{$b} <=> $seq_len{$a}} keys %seq_len){
	my $c_c='';
	my $id=0;
	my $th_c=$th_cover/100*$seq_len{$genome};
	my $th_match=$th_id*$th_c/100;
	print "$genome - length $seq_len{$genome} - th will be $th_c bp / $th_match matches\n";
	foreach my $seed (keys %store_seeds){
		if (defined($store{$genome}{$seed})){
			$store{$genome}{$seed}{"match"}/=2; # Because we took hits of A vs B and B vs A
			$store{$genome}{$seed}{"cover"}/=2; # Same thing
			if ($store{$genome}{$seed}{"match"}>=$th_match && $store{$genome}{$seed}{"cover"}>=$th_c){
				my $id_temp=$store{$genome}{$seed}{"match"}/$store{$genome}{$seed}{"cover"}*100;
				if ($id_temp>$id){
					$c_c=$seed;
					$id=$store{$genome}{$seed}{"match"}/$store{$genome}{$seed}{"cover"}*100;
				}
			}
		}
	}
	if ($c_c eq ''){
		$store_seeds{$genome}=1;
		print "$genome is a new seed\n";
	}
	else{
		$store_clustered{$c_c}{$genome}=$id;
		print "$genome is now clustered with $c_c ($store_clustered{$c_c}{$genome})\n";
	}
# 	<STDIN>;
}


my $c_id=0;
open my $s1,">",$out_file;
foreach my $genome (sort {$seq_len{$b} <=> $seq_len{$a}} keys %store_seeds){
	print $s1 ">Cluster_".$c_id."\t$genome\t$seq_len{$genome}\n";
	foreach my $clustered (sort {$seq_len{$b} <=> $seq_len{$a}} keys %{$store_clustered{$genome}}){
		print $s1 "$clustered\t$store_clustered{$genome}{$clustered}\n";
	}
	$c_id++;
}
close $s1;

print "## Now printing out seeds as a fasta file\n";
open my $s2,">",$out_file_seeds;
open my $fa,"<",$fasta_file;
my $tag=0;
while(<$fa>){
	chomp($_);
	if ($_=~/^>(.*)/){
		my $id=$1;
		print "$id\n";
		$tag=0;
		if ($store_seeds{$id}==1){
			$tag=1;
			print $s2 "$_\n";
		}
	}
	elsif($tag==1){
		print $s2 "$_\n";
	}
}
close $fa;