typedef volatile unsigned short h;
#define VRAM 0x06000000
#define ALL 0x04000000

void draw_point(int x1,int y1,h color);

int main (void){
	
	*(h*) ALL = 0x0F03;
		
	h color;
	color = (h) 0x7FE0;
	h *p;
	p = (h*) VRAM;
	int i;
	for(i=0;i<240*160;i++){
		*p = color;
		p++;
	}
		
	int x1;
	int y1;
	h color1;
	x1 = 104;
	y1 = 99;
	color1 = (h) 0x001F;
	draw_point(x1,y1,color1);
	while(1);
	return (0);
}


void draw_point(int x1,int y1,h color){
	h *xy;
	xy = (h*)(VRAM+(240*y1+x1)*2);
	*xy = color;
}
