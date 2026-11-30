#ifndef TAS_H
#define TAS_H

typedef struct {
    int locked;
} tas;

static void tas_lock_init(tas *lock) {
    lock->locked = 0;
}

static void tas_lock(tas *lock) {
    int value = 1;
    while( value != 0) {
        __asm__ __volatile__("xchg %0, %1" : "+r"(value), "+m"(lock->locked) : : "memory");
    }
}

static void tas_unlock(tas *lock) {
    __asm__ __volatile__("movl $0, %0" : "=m"(lock->locked) : : "memory");
}

#endif

