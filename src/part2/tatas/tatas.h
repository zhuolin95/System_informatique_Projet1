#ifndef TATAS_H
#define TATAS_H

typedef struct {
    int locked;
} tatas;

static void tatas_lock_init(tatas *lock) {
    lock->locked = 0;

}   

static void tatas_lock(tatas *lock) {
    int value = 1;

    while (1) {
        value = 1;
        while (value !=0){
            __asm__ __volatile__("movl %1, %0" : "=r"(value) : "m"(lock->locked) : "memory");
            if (value != 0 ){
                __asm__ __volatile__("pause");
            } 

        }

        value = 1;
        __asm__ __volatile__("xchg %0, %1" : "+r"(value), "+m"(lock->locked) : : "memory");
        if (value == 0) {
            return;

        }
    }
    
}

static void tatas_unlock(tatas *lock) {
    __asm__ __volatile__("movl $0, %0" : "=m"(lock->locked) : : "memory");
}

#endif