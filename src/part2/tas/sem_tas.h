#ifndef SEM_TAS_H
#define SEM_TAS_H

#include "tas.h"

typedef struct {
    volatile int count;
    tas lock;
} sem_tas_t;

static inline void sem_tas_init(sem_tas_t *sem, int value) {
    sem->count = value;
    tas_lock_init(&sem->lock);
}

static inline void sem_tas_wait(sem_tas_t *sem) {
    while (1) {
        tas_lock(&sem->lock);
        if (sem->count > 0) {
            sem->count--;
            tas_unlock(&sem->lock);
            return;
        }
        tas_unlock(&sem->lock);
        __asm__ __volatile__("pause");
    }
}

static inline void sem_tas_post(sem_tas_t *sem) {
    tas_lock(&sem->lock);
    sem->count++;
    tas_unlock(&sem->lock);
}

#endif