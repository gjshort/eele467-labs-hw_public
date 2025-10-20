/*-----------------------------------
*
* EELE 467: Lab 8 - C LED Patterns
*
* Griffin Short
*
*----------------------------------*/

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <sys/mman.h> // mmap
#include <fcntl.h>    // file open flags
#include <unistd.h>   // getting memory page size

char parse_cli_args(int argc, char **argv) {

	int opt;
	bool has_pattern = false;
	bool has_file    = false;
	bool has_help	 = false;
	bool has_verbose = false;

	while((opt = getopt(argc, argv, "hvp:f:")) != -1) {
		switch(opt) {
		case 'h':

		case 'v':

		case 'f':

		case 'p':

		}
	}

	return '0';
}

int main(int argc, char **argv) { 

	return 0;

}
