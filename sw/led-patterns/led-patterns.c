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
#include <signal.h>   // Ctrl-C catch

//------------------------------------------------
//		   GLOBAL VARS

// Variables to point to arrays of patterns
// and their associated display time
int *patterns;
int *times;

int file_pattern_fd = -1;
bool verbose_out = false;

//------------------------------------------------


void signal_handler(int sig_num)
{
	if(sig_num == SIGINT)
	{
		printf("\n");
		if (file_pattern_fd != -1) // Reading file
		{	
			printf("Caught during file read.\n");
			close(file_pattern_fd);
		}
		exit(0);
	}
}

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
	fprintf(stderr, "Error: Both '-f' and '-p' options provided. Program only accpets one.\n");
}

void parse_file_args(int pattern_file_fd)
{
	sleep(5);
}

char parse_cli_args(int argc, char **argv) 
{
	if(argc == 1) 
	{
		print_help();
		return -1;
	}
	
	int  opt;
	bool has_pattern = false;
	bool has_file    = false;
	bool verbose_out = false;
	char *file_path;	

	while ((opt = getopt(argc, argv, "hvp:f:")) != -1) 
	{	
		switch (opt) 
		{
		case 'h':
			print_help();
			return -1;
			break;
		case 'v':
			verbose_out = true;
			break;
		case 'f':
			if (has_pattern == true)
			{
				print_pf_error();
				return -1;
			}
			else 
			{
				file_path = optarg; 
				has_file = true;
			}
			break;
		case 'p':	
			if (has_file == true) 
			{
				print_pf_error();
				return -1;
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

	// Open file containing patterns.
	if (has_file == true)
	{
		int pattern_file_fd = open(file_path, O_RDONLY);
		if (pattern_file_fd == -1)
		{
			fprintf(stderr, "Invalid file path: %s\n", file_path);
			return -1;
		}
		else
		{
			return pattern_file_fd; // Caller must close this file!
		}
	}

	return -1;
}

int main(int argc, char **argv) 
{ 
	// Wrap program in Ctrl-C catch
	struct sigaction act;
	act.sa_handler = &signal_handler;
	sigemptyset(&act.sa_mask);
	act.sa_flags = 0;
	
	if (sigaction(SIGINT, &act, NULL) == -1)
	{
		fprintf(stderr, "Failed to setup sigaction for SIGINT.\n");
	}	

	int arg_return = parse_cli_args(argc, argv);
	
	switch (arg_return) 
	{
	case -1:	// ERROR
		return -1;
		break;
	case -2:	// Patterns given by -p options. 
		break;
	default:	// File descriptor returned
		file_pattern_fd = arg_return;
		parse_file_args(file_pattern_fd);	
		close(file_pattern_fd);
		//printf("File closed!\n");
		break;
	}

	return 0;

}
