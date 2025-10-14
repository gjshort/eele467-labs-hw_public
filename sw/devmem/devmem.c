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
	printf("ADDRESS: 0x%x.\n", ADDRESS);
	
	// Open /dev/mem, which is image of system memory
	// Use synchronous write operations (O_SYNC) to ensure
	// write to hardware before returning from write func.
	int fd = open("/dev/mem", O_RDWR | O_SYNC);
	if(fd == -1) {
		fprintf(stderr, "Failed to open /dev/mem.\n");
		return 1;
	}

	// PAGE_SIZE - 1 is the max sub-address of a page. Inverting the mask
	// sets the number of bits used to represent the sub-address of a page
	// to 0...or the first address in a page. So when AND'ing the passed address
	// with this mask, we are aligning the address with the beginning of a page
	// by forcing the page sub-address bits to be 0.
	uint32_t page_aligned_addr = ADDRESS & ~(PAGE_SIZE - 1);
	printf("memory addresses:\n");
	printf("-------------------------------------------------------------------\n");
	printf("page aligned address = 0x%x\n", page_aligned_addr);

	// Map a page of physical memory into virtual memory
	uint32_t *page_virtual_addr = (uint32_t*)mmap(NULL, PAGE_SIZE, PROT_READ | PROT_WRITE, MAP_SHARED, fd, page_aligned_addr);
	if(page_virtual_addr == MAP_FAILED) {
		fprintf(stderr, "Failed to map memory.\n");
		return 1;
	}
	printf("page_virtual_addr = %p\n", page_virtual_addr);

	// Compute page offset address, or page sub-address of the
	// target address
	uint32_t offset_in_page = ADDRESS & (PAGE_SIZE - 1);
	printf("Offset in page = 0x%x\n", offset_in_page);

	// Calculate target's full virtual address by adding the target's offset
	// in the page to the page's base virtual address. offset_in_page is in bytes (what we want),
	// but adding to page_virtual_addr will add multiples of 4 bytes. So divide by 4 bytes.  
	volatile uint32_t *target_virtual_addr = page_virtual_addr + (offset_in_page / sizeof(uint32_t*));
	printf("Virtual target address: 0x%p\n", target_virtual_addr);
	printf("-------------------------------------------------------------------\n");	


	// Perform read/write depending on if argv[2] exists	
	if(is_write) {
		const uint32_t VALUE = strtoul(argv[2], NULL, 0);
		*target_virtual_addr = VALUE;
	}
	else {
		printf("\nValue at 0x%x = 0x%x\n", ADDRESS, *target_virtual_addr);
	}

	return 0;
}
// ------------------- END MAIN --------------------------










