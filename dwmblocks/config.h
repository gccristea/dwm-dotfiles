//Modify this file to change what commands output to your statusbar, and recompile using the make command.
static const Block blocks[] = {
	/*Icon*/	/*Command*/		/*Update Interval*/	/*Update Signal*/
	{"",	"sb-cpu",	3,	18},
	{"",	"sb-memory",	5,	14},
	{"",	"sb-volume",	5,	10},
	{"",	"sb-microphone",	0,	12},
	{"",	"sb-brightness",	0,	13},
	{"",	"sb-battery",	5,	3},
	{"",	"sb-internet",	5,	4},
	{"",	"sb-notifications",	2,	11},
	{"",	"sb-clock",	1,	1},
};

//Sets delimiter between status commands. NULL character ('\0') means no delimiter.
static char *delim = "  ";

// Have dwmblocks automatically recompile and run when you edit this file in
// vim with the following line in your vimrc/init.vim:

// autocmd BufWritePost ~/.local/src/dwmblocks/config.h !cd ~/.local/src/dwmblocks/; sudo make install && { killall -q dwmblocks;setsid dwmblocks & }
