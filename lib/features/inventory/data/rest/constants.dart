/// Authenticated products API (see backend `router.go`).
const pathProducts = '/v1/user/products';

String pathProduct(String productId) => '$pathProducts/$productId';
