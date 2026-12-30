// Startup code so the game links with the MinGW-w64 import libraries instead of
// the MSVC C runtime. Only needed when cross-building from Linux or macOS.
// It provides the four symbols the link is missing:
// mainCRTStartup, __chkstk, _fltused and _tls_index (with its TLS directory).

typedef unsigned long long u64;
typedef void (*tls_callback)(void *, unsigned long, void *);
typedef void (*init_fn)(void);
typedef int (*init_c_fn)(void);

int _fltused = 0x9875;
unsigned int _tls_index = 0;

#pragma section(".tls", long, read, write)
#pragma section(".tls$ZZZ", long, read, write)
#pragma section(".CRT$XLA", long, read)
#pragma section(".CRT$XLZ", long, read)
#pragma section(".CRT$XIA", long, read)
#pragma section(".CRT$XIZ", long, read)
#pragma section(".CRT$XCA", long, read)
#pragma section(".CRT$XCZ", long, read)
#pragma section(".rdata$T", long, read)

__declspec(allocate(".tls")) char _tls_start = 0;
__declspec(allocate(".tls$ZZZ")) char _tls_end = 0;
__declspec(allocate(".CRT$XLA")) tls_callback __xl_a = 0;
__declspec(allocate(".CRT$XLZ")) tls_callback __xl_z = 0;
__declspec(allocate(".CRT$XIA")) init_c_fn __xi_a = 0;
__declspec(allocate(".CRT$XIZ")) init_c_fn __xi_z = 0;
__declspec(allocate(".CRT$XCA")) init_fn __xc_a = 0;
__declspec(allocate(".CRT$XCZ")) init_fn __xc_z = 0;

struct tls_directory {
    u64 start, end, index, callbacks;
    unsigned int zero_fill, characteristics;
};

__declspec(allocate(".rdata$T")) const struct tls_directory _tls_used = {
    (u64)&_tls_start, (u64)&_tls_end, (u64)&_tls_index, (u64)(&__xl_a + 1), 0, 0
};

// Universal CRT, present on every Windows 10 and 11.
int _configure_narrow_argv(int mode);
int _initialize_narrow_environment(void);
int *__p___argc(void);
char ***__p___argv(void);
__declspec(noreturn) void exit(int code);

int main(int argc, char **argv);

void mainCRTStartup(void) {
    for (init_c_fn *f = &__xi_a + 1; f < &__xi_z; f++)
        if (*f && (*f)() != 0) exit(255);
    for (init_fn *f = &__xc_a + 1; f < &__xc_z; f++)
        if (*f) (*f)();
    _configure_narrow_argv(1);
    _initialize_narrow_environment();
    exit(main(*__p___argc(), *__p___argv()));
}

// Touch each stack page in order so the guard page can grow the stack.
// RAX holds the frame size and every register is preserved.
__asm__(
    ".text\n"
    ".globl __chkstk\n"
    "__chkstk:\n"
    "  pushq %rcx\n"
    "  pushq %rax\n"
    "  cmpq $0x1000, %rax\n"
    "  leaq 24(%rsp), %rcx\n"
    "  jb 2f\n"
    "1:\n"
    "  subq $0x1000, %rcx\n"
    "  testq %rcx, (%rcx)\n"
    "  subq $0x1000, %rax\n"
    "  cmpq $0x1000, %rax\n"
    "  ja 1b\n"
    "2:\n"
    "  subq %rax, %rcx\n"
    "  testq %rcx, (%rcx)\n"
    "  popq %rax\n"
    "  popq %rcx\n"
    "  retq\n"
);
