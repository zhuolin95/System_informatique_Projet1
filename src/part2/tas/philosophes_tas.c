#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include "tas.h"

#define CYCLES 1000000

int N;
tas *chopsticks;

void* philosopher(void* arg) {
    int id = *(int*)arg;
    int left = id;
    int right = (id + 1) % N;

    for (int i = 0; i < CYCLES; i++) {
        if (left < right) {
            tas_lock(&chopsticks[left]);
            tas_lock(&chopsticks[right]);
        } else {
            tas_lock(&chopsticks[right]);
            tas_lock(&chopsticks[left]);
        }

        if (left < right) {
            tas_unlock(&chopsticks[right]);
            tas_unlock(&chopsticks[left]);
        } else {
            tas_unlock(&chopsticks[left]);
            tas_unlock(&chopsticks[right]);
        }
    }
    return NULL;
}

int main(int argc, char* argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s <number_of_philosophers>\n", argv[0]);
        return EXIT_FAILURE;
    }

    N = atoi(argv[1]);
    if (N <= 1) {
        return EXIT_SUCCESS;
    }

    pthread_t *threads = malloc(N * sizeof(pthread_t));
    int *ids = malloc(N * sizeof(int));
    chopsticks = malloc(N * sizeof(tas));

    for (int i = 0; i < N; i++) {
        tas_lock_init(&chopsticks[i]);
    }

    for (int i = 0; i < N; i++) {
        ids[i] = i;
        pthread_create(&threads[i], NULL, philosopher, &ids[i]);
    }

    for (int i = 0; i < N; i++) {
        pthread_join(threads[i], NULL);
    }

    free(threads);
    free(ids);
    free(chopsticks);

    return EXIT_SUCCESS;
}