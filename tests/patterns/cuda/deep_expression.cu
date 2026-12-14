void run() {
  // ERROR: match
  observe((kernel<<<nested(), 32>>>(), 1));
  // ERROR: match
  observe((kernel<<<1, 32>>>(nested()), 1));
  observe((kernel<<<1, 32>>>(), 1));
}
