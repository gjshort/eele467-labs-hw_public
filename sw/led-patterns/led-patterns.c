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

void print_help()
{
	printf("usage: led-patterns [-h] [-v] [-f FILE_NAME | -p PATTERN]\n\n");
	printf("options:\n");
	printf("  -h           show this help message and exit.\n");
	printf("  -v           show what LED pattern is being displayed and for how long.\n");
	printf("  -f FILE_NAME uses the LED patterns and times specified ");
	printf("in FILE_NAME with the format: <pattern> <time> on each line.\n");
	printf("  -p PATTERN   uses the LED patterns and times specified ");
	printf("by the argument, PATTERN, to this option with the format <pattern>,<time>.\n");
}

void print_pf_error()
{
	fprintf(stderr, "Error: Both '-f' and '-p' options provided. Program only accpets one.");
}

void parse_file_args()
{

}

char parse_cli_args(int argc, char **argv) 
{
	if(argc == 1) {
		print_help();
		return '0';
	}
	
	int  opt;
	bool has_pattern = false;
	bool has_file    = false;
	bool has_verbose = false;	

	while ((opt = getopt(argc, argv, "hvp:f:")) != -1) 
	{	
		switch (opt) 
		{
		case 'h':
			print_help();
			return '0';
			break;
		case 'v':
			has_verbose = true;
			break;
		case 'f':
			if (has_pattern == true)
			{
				print_pf_error();
				return '0';
			}
			else 
			{
				// Get file name
				has_file = true;
			}
			break;
		case 'p':	
			if (has_file == true) 
			{
				print_pf_error();
				return '0';
			}
			else 
			{
				// Get pattern arg
				has_pattern = true;
			}
			break;
		default:
			// Invalid args
			break;
		}
	
	}	

	return '0';
}

int main(int argc, char **argv) 
{ 
	
	char arg = parse_cli_args(argc, argv);
	
	switch (arg) {
	case '0':	// ERROR
		return -1;
		break;
	default:
		break;
	}

	return 0;

}
