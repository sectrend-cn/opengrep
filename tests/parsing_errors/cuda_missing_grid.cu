void run() {
    kernel<<<, 32>>>();
    kernel<<<1, 32>>>();
}
