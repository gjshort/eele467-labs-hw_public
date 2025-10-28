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
#define HPS_LED_CTRL_REG_NUM 0
#define BASE_PERIOD_REG_NUM  1
#define LED_REG_NUM          2
#define LED_PAT_BASE_ADDR    0xFF200000

bool verbose_out = false;

// For holding the args from -p options
int *patterns;
unsigned int *times;
int num_of_patterns = 0;

// For performing file and hardware I/O
int devmem_fd = 0; 
FILE *pattern_file_fd = NULL; 
volatile uint32_t *hps_led_ctrl_reg_addr = NULL;
volatile uint32_t *led_reg_addr = NULL;

//------------------------------------------------

/**
* signal_handler() - defines behavior upon signal interrupt from OS
* @sig_num: code associated with the signal
*
* This handler defines the behavior for the SIGINT signal (Ctrl-C).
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
		if (pattern_file_fd != NULL) // Pattern file is open
		{	
			printf("Caught during file read.\n");
			fclose(pattern_file_fd);
		}
		if (devmem_fd != 0) // /dev/mem is open
		{
			*hps_led_ctrl_reg_addr = 0;			
			printf("Closing /dev/mem.\n");
			close(devmem_fd);
		}
		if (patterns != NULL)
		{
			free(patterns);
		}
		if (times != NULL)
		{
			free(times);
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
	printf("  -f FILE_NAME uses the LED patterns and times specified in FILE_NAME\n");
	printf("               with the format: <pattern> <time> on each line.\n");
	printf("  -p PATTERN   uses the LED patterns and times specified by the\n");
	printf("	       argument, PATTERN, to this option with the format <pattern>,<time>.\n");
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
* print_pattern_opt_error() - prints the error message when argument for -p is incorrect
*
*/
void print_pattern_opt_error()
{
	fprintf(stderr, "Invalid argument for -p option. Must be <pattern>,<time>.\n");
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
* get_virtual_addr() - gets the virtual address of a physical memory address within a page
* @devmem_fd: file descriptor for the previously opened /dev/mem file
* @base_addr: the physical base address on the SOC needed to be accessed
*
* This function maps a page of memory aligned to the system's page size
* and then calculates the offset into the page that the given 'base_addr'
* is at.
*
* Return: the virtual address of the given physical address in a mapped page
*
*/
volatile uint32_t *get_virtual_addr(uint32_t base_addr)
{
	const size_t PAGE_SIZE = sysconf(_SC_PAGE_SIZE);

	// Map physical page to virtual for direct I/O
	uint32_t page_aligned_addr = base_addr & ~(PAGE_SIZE - 1);
	uint32_t *page_virtual_addr = (uint32_t*)mmap(NULL, PAGE_SIZE, PROT_READ | PROT_WRITE, MAP_SHARED, devmem_fd, page_aligned_addr);
	if (page_virtual_addr == MAP_FAILED)
	{
		fprintf(stderr, "Failed to map memory\n");
		return NULL;
	}

	uint32_t offset_in_page = base_addr & (PAGE_SIZE - 1);

	volatile uint32_t *target_virtual_addr = page_virtual_addr + (offset_in_page / sizeof(uint32_t*));

	return target_virtual_addr;
}

/**
* parse_file_args() - parses a file and displays the given LED patterns
* @pattern_file_fd: the FILE object for the file to read the patterns from.
*
* Takes an open text file containing LED patterns and their hold times.
* Will display the pattern for its specified time one line at a time
* down the file and then the program will terminate.
*
* First, the virtual address of the LED Patterns FPGA component is fetched.
* Then, by adding the correct address offsets, the memory mapped registers
* in the FPGA can be written to in order to change the pattern on the LEDs. 
*
*/
void parse_file_args(FILE *pattern_file_fd)
{	
	// Open devmem for physical LED I/O
	devmem_fd = open("/dev/mem", O_RDWR | O_SYNC);
	if (devmem_fd == -1)
	{
		fprintf(stderr, "Failed to open /dev/mem.\n");	
		fclose(pattern_file_fd);	
		exit(1);
	}

	// Get FPGA register virtual addresses	
	volatile uint32_t *led_patterns_comp_addr = get_virtual_addr(LED_PAT_BASE_ADDR);
	if (led_patterns_comp_addr == NULL)
	{	
		fclose(pattern_file_fd);	
		close(devmem_fd);
		exit(1);
	}
	hps_led_ctrl_reg_addr  = led_patterns_comp_addr + HPS_LED_CTRL_REG_NUM;
	led_reg_addr           = led_patterns_comp_addr + LED_REG_NUM;
	
	*hps_led_ctrl_reg_addr = 1; // This program now controlling the LEDs

	char line_buffer[32];
	int pattern;
	unsigned int display_time;	

	// Read file line-by-line
	while (fgets(line_buffer, sizeof(line_buffer), pattern_file_fd) != NULL)
	{
		if (sscanf(line_buffer, " %x %u ", &pattern, &display_time) != 2)
		{
			fprintf(stderr, "Invalid formatting in pattern file. Must be: <pattern> <time>\n");
			*hps_led_ctrl_reg_addr = 0;
			fclose(pattern_file_fd);	
			close(devmem_fd);
			exit(1);
		}
	
		pattern &= 0xFF; // Only 8 LEDs to write to
	
		if (verbose_out == true)
		{
			print_verbose(pattern, display_time);
		}
					
		*led_reg_addr = pattern;	
		usleep(display_time * 1000); // Hold LED values for ___ msecs

		memset(line_buffer, 0, sizeof(line_buffer));
	}

	*hps_led_ctrl_reg_addr = 0;
	fclose(pattern_file_fd);
	close(devmem_fd);
}

/**
* loop_patterns() - displays the patterns from -p args until stopped
*
* The patterns and display times passed in to the program from
* the -p options are stored in the 'patterns' and 'times' arrays.
* This function loops through the array and displays each pattern
* for its specified time on repeat until Ctrl-C is pressed.
*
*/
void loop_patterns()
{	
	// Open devmem for physical LED I/O
	devmem_fd = open("/dev/mem", O_RDWR | O_SYNC);
	if (devmem_fd == -1)
	{
		fprintf(stderr, "Failed to open /dev/mem.\n");	
		fclose(pattern_file_fd);	
		exit(1);
	}

	// Get FPGA register virtual addresses	
	volatile uint32_t *led_patterns_comp_addr = get_virtual_addr(LED_PAT_BASE_ADDR);
	if (led_patterns_comp_addr == NULL)
	{	
		fclose(pattern_file_fd);	
		close(devmem_fd);
		exit(1);
	}
	hps_led_ctrl_reg_addr  = led_patterns_comp_addr + HPS_LED_CTRL_REG_NUM;
	led_reg_addr           = led_patterns_comp_addr + LED_REG_NUM;
	
	*hps_led_ctrl_reg_addr = 1; // This program now controlling the LEDs

	// Loop through patterns until Ctrl-C
	int loop = 0;
	while (true)
	{	
		if (loop >= num_of_patterns)
		{
			loop = 0;
		}
		
		if (verbose_out == true)
		{
			print_verbose(patterns[loop], times[loop]);
		}
					
		*led_reg_addr = patterns[loop];	
		usleep(times[loop] * 1000); // Hold LED values for ___ msecs
		loop++;
	}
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
	int patt_temp = 0;
	unsigned int disp_temp = 0;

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
				if (sscanf(optarg, " %x,%d ", &patt_temp, &disp_temp) != 2)
				{
					print_pattern_opt_error();
					return PARSE_CLI_ERR;
				}
			
				// Expand array for new pattern	
				num_of_patterns++;
				int *temp_pat_ptr = (int*)realloc(patterns, sizeof(int)*num_of_patterns);
				if (temp_pat_ptr == NULL)
				{
					fprintf(stderr, "Could not reallocate memory.\n");
					return PARSE_CLI_ERR;
				}
				patterns = temp_pat_ptr;
				patterns[num_of_patterns - 1] = (patt_temp & 0xFF);		
	
				// ... display time
				unsigned int *temp_disp_ptr = (unsigned int*)realloc(times, sizeof(unsigned int)*num_of_patterns);
				if (temp_disp_ptr == NULL)
				{
					fprintf(stderr, "Could not reallocate memory.\n");
					return PARSE_CLI_ERR;
				}
				times = temp_disp_ptr;
				times[num_of_patterns - 1] = disp_temp;
					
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

	else if (has_pattern == true)
	{
		return PATTERN_OPT;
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
		if (patterns != NULL)
		{
			free(patterns);
		}
		if (times != NULL)
		{
			free(times);
		}
		return 1;
		break;
	case PATTERN_OPT:				// Patterns given by -p options. 
		loop_patterns();
		break;
	case FILE_READ_OPT:				
		parse_file_args(pattern_file_fd);	// Patterns read in text file	
		break;
	default:
	}

	return 0;

}
