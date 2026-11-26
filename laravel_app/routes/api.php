<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;

// Mock database seed in PHP for immediate rich API responses matching PRD Section 17 & 19
function getProducts() {
    return [
        [
            'id' => 'p_01',
            'category_id' => 'c_01',
            'category_name' => 'Elektronik',
            'name' => 'Sony WH-1000XM5 Wireless Headphone',
            'description' => 'Headphone peredam kebisingan nirkabel premium terdepan di industri dari Sony.',
            'price' => 6500000,
            'discount_price' => 5200000,
            'discount_percent' => 20,
            'stock' => 12,
            'rating_avg' => 4.8,
            'review_count' => 1285,
            'thumbnail_url' => 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
            'is_featured' => true,
            'images' => [
                ['id' => 'img_1', 'product_id' => 'p_01', 'url' => 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800'],
                ['id' => 'img_2', 'product_id' => 'p_01', 'url' => 'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=800'],
            ],
            'variants' => [
                ['id' => 'v_01', 'name' => 'Hitam Matte', 'sku' => 'SONY-XM5-BLK', 'stock' => 8, 'price_override' => null],
                ['id' => 'v_02', 'name' => 'Silver Platinum', 'sku' => 'SONY-XM5-SLV', 'stock' => 4, 'price_override' => null],
            ],
        ],
        [
            'id' => 'p_02',
            'category_id' => 'c_02',
            'category_name' => 'Gadget',
            'name' => 'Apple iPhone 15 Pro Max 256GB',
            'description' => 'Desain titanium tangguh dan ringan dengan chip A17 Pro revolusioner.',
            'price' => 24999000,
            'discount_price' => 22499000,
            'discount_percent' => 10,
            'stock' => 5,
            'rating_avg' => 4.9,
            'review_count' => 3420,
            'thumbnail_url' => 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=500',
            'is_featured' => true,
            'images' => [
                ['id' => 'img_3', 'product_id' => 'p_02', 'url' => 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=800'],
            ],
            'variants' => [
                ['id' => 'v_03', 'name' => 'Natural Titanium', 'sku' => 'IP15P-NAT', 'stock' => 3, 'price_override' => null],
                ['id' => 'v_04', 'name' => 'Blue Titanium', 'sku' => 'IP15P-BLU', 'stock' => 2, 'price_override' => null],
            ],
        ],
        [
            'id' => 'p_03',
            'category_id' => 'c_03',
            'category_name' => 'Fashion Pria',
            'name' => 'Orenji Oxford Cotton Casual Shirt',
            'description' => 'Kemeja pria lengan panjang berbahan katun Oxford premium.',
            'price' => 349000,
            'discount_price' => 249000,
            'discount_percent' => 28,
            'stock' => 35,
            'rating_avg' => 4.6,
            'review_count' => 450,
            'thumbnail_url' => 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=500',
            'is_featured' => true,
            'images' => [],
            'variants' => [],
        ],
        [
            'id' => 'p_04',
            'category_id' => 'c_04',
            'category_name' => 'Fashion Wanita',
            'name' => 'Minimalist Tote Bag Kulit Vegan',
            'description' => 'Tas selempang & bahu wanita dengan kompartemen luas laptop 14 inci.',
            'price' => 499000,
            'discount_price' => 329000,
            'discount_percent' => 34,
            'stock' => 22,
            'rating_avg' => 4.7,
            'review_count' => 780,
            'thumbnail_url' => 'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=500',
            'is_featured' => true,
            'images' => [],
            'variants' => [],
        ],
    ];
}

function getCategories() {
    return [
        ['id' => 'c_01', 'name' => 'Elektronik', 'slug' => 'elektronik', 'icon_url' => 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=120'],
        ['id' => 'c_02', 'name' => 'Gadget', 'slug' => 'gadget', 'icon_url' => 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=120'],
        ['id' => 'c_03', 'name' => 'Fashion Pria', 'slug' => 'fashion-pria', 'icon_url' => 'https://images.unsplash.com/photo-1516257984-b1b4d707412e?w=120'],
        ['id' => 'c_04', 'name' => 'Fashion Wanita', 'slug' => 'fashion-wanita', 'icon_url' => 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=120'],
        ['id' => 'c_05', 'name' => 'Rumah Tangga', 'slug' => 'rumah-tangga', 'icon_url' => 'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?w=120'],
        ['id' => 'c_06', 'name' => 'Olahraga', 'slug' => 'olahraga', 'icon_url' => 'https://images.unsplash.com/photo-1517649763962-0c623266ddc0?w=120'],
    ];
}

// 1. Home Endpoint (PRD Section 19.3)
Route::get('/home', function () {
    $products = getProducts();
    return response()->json([
        'data' => [
            'banners' => [
                [
                    'id' => 'b_01',
                    'title' => 'Super Sale Elektronik 50%',
                    'subtitle' => 'Cashback hingga 50%',
                    'image_url' => 'https://images.unsplash.com/photo-1550009158-9ebf69173e03?w=800',
                ],
                [
                    'id' => 'b_02',
                    'title' => 'Gaya Maksimal, Hemat Total',
                    'subtitle' => 'Koleksi fashion terbaru',
                    'image_url' => 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
                ],
            ],
            'categories' => getCategories(),
            'flash_sale' => $products,
            'recommended' => $products,
            'best_selling' => array_reverse($products),
        ]
    ]);
});

// 2. Categories Endpoint
Route::get('/categories', function () {
    return response()->json(['data' => getCategories()]);
});

// 3. Products Listing Endpoint with Filters (PRD Section 19.3)
Route::get('/products', function (Request $request) {
    $products = getProducts();
    $q = $request->query('q');
    $categoryId = $request->query('category_id');

    if ($q) {
        $products = array_filter($products, fn($p) => stripos($p['name'], $q) !== false);
    }
    if ($categoryId) {
        $products = array_filter($products, fn($p) => $p['category_id'] === $categoryId);
    }

    return response()->json([
        'data' => array_values($products),
        'meta' => [
            'page' => (int) $request->query('page', 1),
            'limit' => 20,
            'total' => count($products),
            'has_more' => false,
        ]
    ]);
});

// 4. Product Detail Endpoint
Route::get('/products/{id}', function ($id) {
    $products = getProducts();
    foreach ($products as $p) {
        if ($p['id'] === $id) {
            return response()->json(['data' => $p]);
        }
    }
    return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Produk tidak ditemukan']], 404);
});

// 5. Auth Endpoints (PRD Section 19.2)
Route::post('/auth/login', function (Request $request) {
    $email = $request->input('email');
    return response()->json([
        'data' => [
            'user' => [
                'id' => 'u_01',
                'name' => explode('@', $email)[0],
                'email' => $email,
                'phone' => '081234567890',
            ],
            'access_token' => 'mock_token_' . md5($email),
            'refresh_token' => 'mock_refresh_' . md5($email),
        ]
    ]);
});

Route::post('/auth/register', function (Request $request) {
    return response()->json([
        'data' => [
            'user' => [
                'id' => 'u_01',
                'name' => $request->input('name', 'User Orenji'),
                'email' => $request->input('email'),
                'phone' => '081234567890',
            ],
            'access_token' => 'mock_token_registered',
            'refresh_token' => 'mock_refresh_registered',
        ]
    ], 201);
});

Route::get('/auth/profile', function () {
    return response()->json([
        'data' => [
            'id' => 'u_01',
            'name' => 'Yann Pratama',
            'email' => 'yann@mail.com',
            'phone' => '081234567890',
        ]
    ]);
});

// 6. Shipping & Coupons
Route::get('/shipping/options', function () {
    return response()->json([
        'data' => [
            ['code' => 'REG', 'name' => 'Reguler (J&T Express)', 'cost' => 15000, 'eta_days' => '2-3 hari'],
            ['code' => 'EXP', 'name' => 'Ekspres (Next Day)', 'cost' => 30000, 'eta_days' => '1 hari'],
        ]
    ]);
});

Route::post('/coupons/validate', function (Request $request) {
    $code = strtoupper($request->input('code'));
    if ($code === 'HEMAT10') {
        return response()->json([
            'data' => [
                'coupon' => ['code' => 'HEMAT10', 'type' => 'percent', 'value' => 10],
                'discount' => 50000,
            ]
        ]);
    }
    return response()->json(['error' => ['code' => 'INVALID_COUPON', 'message' => 'Kupon tidak valid']], 422);
});

