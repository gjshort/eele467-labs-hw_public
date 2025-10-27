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
#include <string.h>
#include <sys/mman.h> // mmap
#include <fcntl.h>    // file open flags
#include <unistd.h>   // getting memory page size
#include <signal.h>   // Ctrl-C catch

//------------------------------------------------
//	     GLOBAL VARS & CONSTANTS

#define PARSE_CLI_ERR -1
#define PATTERN_OPT    0
#define FILE_READ_OPT  1

// Pointers to arrays of patterns and their display times
int *patterns;
int *times;

FILE *pattern_file_fd = NULL;
bool verbose_out = false;

//------------------------------------------------

/**
* signal_handler() - defines behavior upon signal interrupt from OS
* @sig_num: code associated with the signal
*
* This handler will define the behavior for the SIGINT signal (Ctrl-C).
* In the case that the program is executing but not reading from files
* or writing to the FPGA, the handler will just exit the program.
* If a file is open, then the handler will close it before exiting.
* If the LEDs are being written to by the patterns defined in the
* 'patterns' and 'times' arrays, the arrays will be freed and then the
* program will exit.
*
*/
void signal_handler(int sig_num)
{
	if(sig_num == SIGINT)
	{
		printf("\n");
		if (pattern_file_fd != NULL) // File is open
		{	
			printf("Caught during file read.\n");
			fclose(pattern_file_fd);
		}
		exit(0);
	}
}

/**
* print_help() - prints the help/usage info for running the program
*
*/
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

/**
* print_pf_error() - prints the error message when -f AND -p options are given
*
*/
void print_pf_error()
{
	fprintf(stderr, "Error: Both '-f' and '-p' options provided. Program only accpets one.\n");
}

/**
* print_verbose() - prints the pattern and display time as the LEDs are changed
* @pattern: the pattern being written to the LEDs (only lower byte)
* @display_time: the length of time in msec the pattern is being held for
*
*/
void print_verbose(int pattern, unsigned int display_time)
{
	printf("LED pattern = %08b Display time = %5u msec\n", pattern, display_time);
}

/**
* parse_file_args() - parses a file and displays the given LED patterns
* @pattern_file_fd: the FILE object for the file to read the patterns from.
*
* Takes an open text file containing LED patterns and their hold times.
* Will display the pattern for its specified time one line at a time
* down the file and then the program will terminate. 
*
*/
void parse_file_args(FILE *pattern_file_fd)
{
	char line_buffer[32];
	int pattern;
	unsigned int display_time;	

	while (fgets(line_buffer, sizeof(line_buffer), pattern_file_fd) != NULL)
	{
		if (sscanf(line_buffer, " %x %u ", &pattern, &display_time) != 2)
		{
			fprintf(stderr, "Invalid formatting in pattern file. Must be: <pattern> <time>\n");
			fclose(pattern_file_fd);
			exit(1);
		}
	
		pattern &= 0xFF; // Only 8 LEDs to write to
	
		if (verbose_out == true)
		{
			print_verbose(pattern, display_time);
		}
				
		usleep(display_time * 1000); // Hold LED values for ___ msecs

		memset(line_buffer, 0, sizeof(line_buffer));
	}

	fclose(pattern_file_fd);
}

/**
* parse_cli_args() - parses the command line arguments when the program was started
* @argc - the number of CLI arguments
* @argv - an array of strings containing the CLI arguments
*
* The program requires -h or -p or -f, with an optional -v.
* If both -f and -p are given, an error is thrown.
* If -h is given, only the help message is printed.
*
* -f: LED patterns and display times are read from a file 
* -p: LED patterns and display times are given 1 or more times via CLI args
* -v: Verbose output of the patterns being sent to the LEDs
* -h: Program help message
*
*/
int parse_cli_args(int argc, char **argv) 
{
	if (argc == 1) // No options given
	{
		print_help();
		return PARSE_CLI_ERR;
	}
	
	int  opt;
	bool has_pattern = false;
	bool has_file    = false;
	char *file_path;	

	while ((opt = getopt(argc, argv, "hvp:f:")) != -1) 
	{	
		switch (opt) 
		{
		case 'h':
			print_help();
			return PARSE_CLI_ERR;
			break;
		case 'v':
			verbose_out = true;
			break;
		case 'f':
			if (has_pattern == true)
			{
				print_pf_error();
				return PARSE_CLI_ERR;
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
				return PARSE_CLI_ERR;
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

	// If using file to read patterns, open it and pass FILE ptr to global var
	if (has_file == true)
	{
		pattern_file_fd = fopen(file_path, "r"); // CALLER MUST CLOSE! 
		if (pattern_file_fd == NULL)
		{
			fprintf(stderr, "Invalid file path: %s\n", file_path);
			return PARSE_CLI_ERR;
		}

		return FILE_READ_OPT;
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
	case PARSE_CLI_ERR:				// ERROR
		return -1;
		break;
	case PATTERN_OPT:				// Patterns given by -p options. 
		break;
	case FILE_READ_OPT:				
		parse_file_args(pattern_file_fd);	// Patterns read in text file	
		break;
	default:
	}

	return 0;

}
