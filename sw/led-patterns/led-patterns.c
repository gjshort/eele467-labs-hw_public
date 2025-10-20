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

}

void print_pf_error()
{

}

void parse_file_args()
{

}

char parse_cli_args(int argc, char **argv) 
{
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
			if (has_pattern = true)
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
			if (has_file = true) 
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

	return 0;

}
