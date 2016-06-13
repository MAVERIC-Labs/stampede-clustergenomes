# Stampede-ClusterGenomes

## Overview

**Stampede-ClusterGenomes** is a perl script for clustering genomes.

## Installation

The script *assumes* the user is working on Stampede and has access to its modules. If not, then the user must install the following:

* [Perl 5.16](https://www.perl.org/get.html) (should be standard with most distros)
* [MUMmer 3.0](http://mummer.sourceforge.net/) (technically, nucmer)

The user will also need to install the clustergenomes.pl script to their path. This is in the bin directory of this repo.

As long as clustergenomes.pl is found within user's path, the script should be able to find/execute them.

### Inputs

The only input is a FASTA-formatted file with the sequences to cluster (**-f**).

### General Options

**-c**: Percent of the sequence covered. Default: 80.

**-i**: Percent identity to use for clustering. Default: 95. 

### Authors

* Simon Roux (script author)
* Ben Bolduc (Cyverse integration)

For a full list of contributions, see the Contributors file.