/*-------------------------------------------------------
*
* EELE 467: devmem.c for DE10 Nano Linux
*
* Griffin Short
*
*------------------------------------------------------*/


//------------------- INCLUDES --------------------------
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <sys/mman.h> 	// for mmap
#include <fcntl.h>	// for file open flags
#include <unistd.h>	// for getting memory page size
//----------------- END INCLUDES ------------------------


//--------------------- USAGE ---------------------------
void usage() {
	fprintf(stderr, "devmem ADDRESS [VALUE]\n");
	fprintf(stderr, "  devmem can be used to read/write to physical memory via the /dev/mem device.\n");
	fprintf(stderr, "  devmem will only read/write 32-bit values.\n\n");
	fprintf(stderr, "  Arguments:\n");
	fprintf(stderr, "    ADDRESS The address to read/write from/to.\n");
	fprintf(stderr, "    VALUE   The optional value to write to ADDRESS; if not given, a read will be performed.\n");
}
//-------------------- END USAGE -------------------------


// --------------------- MAIN ----------------------------
int main(int argc, char **argv) {

	// Size of a page of memory
	const size_t PAGE_SIZE = sysconf(_SC_PAGE_SIZE);

	if(argc == 1) {
		// No args given, so print usage text and exit
		// Recall argv[0] = program name, so argc >= 1
		usage();
		return 1;
	}
	
	bool is_write = (argc == 3) ? true : false; // If 3rd arg is present, we will try to write it to address

	const uint32_t ADDRESS = strtoul(argv[1], NULL, 0); // 2nd arg is address

	// Open /dev/mem, which is image of system memory
	// Use synchronous write operations (O_SYNC) to ensure
	// write to hardware before returning from write func.
	int fd = open("/dev/mem", O_RDWR | O_SYNC);
	if(fd == -1) {
		fprintf(stderr, "Failed to open /dev/mem.\n");
		return 1;
	}

	uint32_t page_aligned_addr = ADDRESS & ~(PAGE_SIZE - 1);
	printf("memory addresses:\n");
	printf("-------------------------------------------------------------------\n");
	printf("page aligned address = 0x%x\n", page_aligned_addr);



	return 0;
}
// ------------------- END MAIN --------------------------










