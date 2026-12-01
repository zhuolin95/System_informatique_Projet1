#ifndef SEM_TATAS_H
#define SEM_TATAS_H

#include "tatas.h"

typedef struct {
    volatile int count;
    tatas lock;
} sem_tatas_t;

static inline void sem_tatas_init(sem_tatas_t *sem, int value) {
    sem->count = value;
    tatas_lock_init(&sem->lock);
}

static inline void sem_tatas_wait(sem_tatas_t *sem) {
    while (1) {
        tatas_lock(&sem->lock);
        if (sem->count > 0) {
            sem->count--;
            tatas_unlock(&sem->lock);
            return;
        }
        tatas_unlock(&sem->lock);
        __asm__ __volatile__("pause");
    }
}

static inline void sem_tatas_post(sem_tatas_t *sem) {
    tatas_lock(&sem->lock);
    sem->count++;
    tatas_unlock(&sem->lock);
}

#endif