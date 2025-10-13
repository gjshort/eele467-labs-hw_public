/*---------------------------------------
*
* EELE 467: devmem.c for DE10 Nano Linux
*
* Griffin Short
*
*---------------------------------------*/

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <sys/mman.h> 	// for mmap
#include <fcntl.h>	// for file open flags
#include <unistd.h>	// for getting memory page size


void usage() {
	fprintf(stderr, "devmem ADDRESS [VALUE]\n");
	fprintf(stderr, "  devmem can be used to read/write to physical memory via the /dev/mem device.\n");
	fprintf(stderr, "  devmem will only read/write 32-bit values.\n\n");
	fprintf(stderr, "  Arguments:\n");
	fprintf(stderr, "    ADDRESS The address to read/write from/to.\n");
	fprintf(stderr, "    VALUE   The optional value to write to ADDRESS; if not given, a read will be performed.\n");
}


int main(int argc, char **argv) {

	// Size of a page of memory
	const size_t PAGE_SIZE = sysconf(_SC_PAGE_SIZE);

	if(argc == 1) {
		// No args given, so print usage text and exit
		// Recall argv[0] = program name, so argc >= 1
		usage();
		return 1;
	}



	return 0;
}










