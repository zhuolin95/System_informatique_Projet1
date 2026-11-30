#include <pthread.h>
#include <stdlib.h>
#ifdef USE_TATAS
#include "tatas/tatas.h"
typedef tatas lock_type;

#define lock_init(lock) tatas_lock_init(lock)
#define lock_lock(lock) tatas_lock(lock)
#define lock_unlock(lock) tatas_unlock(lock)

#else
#include "tas/tas.h"
typedef tas lock_type;

#define lock_init(lock) tas_lock_init(lock)
#define lock_lock(lock) tas_lock(lock)
#define lock_unlock(lock) tas_unlock(lock)
#endif

#define TOTAL_SECTIONS 32768

typedef struct {
    int operations;
} thread_args;

static lock_type lock;

void *worker(void *arg){
    thread_args *args = (thread_args*) arg;
    for (int i = 0; i < args->operations; i++) {
        lock_lock(&lock);
        // Section critique
        for (int j = 0; j < 10000; j++);

        lock_unlock(&lock);
        

    }
    return NULL;
}

int main(int argc, char *argv[]){

    if (argc != 2) {
        return EXIT_FAILURE;
    }

    int n = atoi(argv[1]);
    pthread_t *threads = malloc(n * sizeof(pthread_t));
    thread_args *args = malloc(n * sizeof(thread_args));

    if (threads == NULL || args == NULL) {
        free(threads);
        free(args);
        return EXIT_FAILURE;
    }

    lock_init(&lock);
    int base = TOTAL_SECTIONS / n;
    int remainder = TOTAL_SECTIONS % n;

    for (int i = 0; i < n; i++) {
        args[i].operations = base + (i < remainder);
    }

    for (int i = 0; i < n; i++){
        pthread_create(&threads[i], NULL, worker, &args[i]);
    }

    for (int i = 0; i < n; i++) {
        pthread_join(threads[i], NULL);
    }

    free(threads);
    free(args);

    return EXIT_SUCCESS;
}