# C LED Patterns README

The led-patterns.c program will write values to the DE10-Nano's LEDs given patterns from the command line or a text file. 8-bit values can be written and will be held on the LEDs for the time specified by the pattern input.

## Usage

### Program Usage Text
	usage: led-patterns [-h] [-v] [-f FILE_NAME | -p PATTERN]

	options:
	  -h           show this help message and exit.
	  -v           show what LED pattern is being displayed and for how long.
	  -f FILE_NAME uses the LED patterns and times specified in FILE_NAME
		       with the format: <pattern> <time> on each line.
	  -p PATTERN   uses the LED patterns and times specified by the
		       argument, PATTERN, to this option with the format <pattern>,<time>.

### Examples
Reading patterns from a text file with verbose output:

`sudo ./led-patterns -f pattern_file.txt -v`

Reading two patterns from the command line:

`sudo ./led-patterns -p 0x55,500 -p 0xAA,500`

Display help:

`./led-patterns -h`


## Building

### Environment 
This code assumes a 32-bit architecture and is written for the DE10-Nano SoC. Testing or design for portability across systems has not been done. Prior to running this program, the FPGA needs to be programmed with the LED Patterns component bit stream as it will be directly modifying the component's memory mapped registers. This can be found in this repository at `quartus/led-patterns.rbf`.

### Compiling
To cross-compile this program from within WSL, run the following inside WSL wherever led-patterns.c lives:

`arm-linux-gnueabihf-gcc -o led-patterns led-patterns.c -Wall`
 
Move the generated executable file to the SoC's Linux file system. This will depend on where the file system is, but in the case where it is being served from WSL via an NFS server, the following command can be run from inside WSL:

`cp led-patterns /srv/nfs/<sub-dir>/led-patterns`

