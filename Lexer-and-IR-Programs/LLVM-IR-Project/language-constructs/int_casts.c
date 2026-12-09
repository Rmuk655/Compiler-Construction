#include <stdio.h>

// Type names used for the casts below. They are signed here (long / int): the committed int_casts.ll
// uses sext, not zext, for the widening.
typedef long uint64;
typedef int uint32;

int main(){
	// Assigning Double to an Int (Narrowing)
	int a = 1;
	double b = 2.0;
	a = (int) b;
	
	// Assigning Int to a Long (Widening)
	int c = 3;
	long d = 4;
	d = (long) c;
	
	// Casts between the typedef integer types
	uint64 e = 20;
	uint32 f = 10;
	e = f;
	//
	c = (int) d;

	return 0;
}
