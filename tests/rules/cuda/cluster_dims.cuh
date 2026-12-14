// ruleid: cuda-runtime-cluster
__global__ void __cluster_dims__() runtime_cluster() {}
// ruleid: cuda-cluster-x-two
__global__ void __cluster_dims__(2) line() {}
// ruleid: cuda-cluster-x-two
__global__ void __cluster_dims__(2, 2) square() {}
// ruleid: cuda-cluster-x-two
__global__ void __cluster_dims__(2, 2, 2) cube() {}
// ok: cuda-runtime-cluster, cuda-cluster-x-two
__global__ void __cluster_dims__(1, 2, 2) slab() {}
// ok: cuda-runtime-cluster, cuda-cluster-x-two
__global__ void unannotated() {}
