<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Orenji E-Commerce API Server</title>
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; background-color: #F6F7F9; margin: 0; padding: 40px 20px; color: #111827; }
        .container { max-width: 800px; margin: 0 auto; background: white; border-radius: 16px; padding: 32px; box-shadow: 0 4px 20px rgba(0,0,0,0.06); }
        .header { display: flex; align-items: center; gap: 16px; margin-bottom: 24px; }
        .logo { width: 56px; height: 56px; background: #FF7A00; border-radius: 14px; display: flex; align-items: center; justify-content: center; color: white; font-size: 28px; font-weight: bold; }
        h1 { margin: 0; font-size: 26px; color: #0F1B2D; }
        .badge { background: #DCFCE7; color: #16A34A; padding: 4px 12px; border-radius: 99px; font-size: 13px; font-weight: 600; display: inline-block; }
        .endpoint-list { list-style: none; padding: 0; margin-top: 24px; }
        .endpoint-item { display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; border: 1px solid #E5E7EB; border-radius: 8px; margin-bottom: 10px; background: #FAFAFA; }
        .method { font-weight: bold; font-size: 12px; padding: 4px 8px; border-radius: 4px; }
        .method.get { background: #E0F2FE; color: #0284C7; }
        .method.post { background: #FEF3C7; color: #D97706; }
        .path { font-family: monospace; font-size: 14px; color: #111827; margin-left: 10px; }
        .btn { display: inline-block; background: #FF7A00; color: white; text-decoration: none; padding: 10px 20px; border-radius: 8px; font-weight: 600; font-size: 14px; margin-top: 16px; }
        .btn:hover { background: #E06600; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">🍊</div>
            <div>
                <h1>Orenji Backend API Server</h1>
                <p style="margin: 4px 0 0 0; color: #6B7280;">Laravel REST API Service untuk Aplikasi E-Commerce Orenji</p>
            </div>
        </div>

        <div style="margin-bottom: 24px;">
            <span class="badge">● Server Berjalan Aktif (Port 8000)</span>
        </div>

        <h3>Daftar Endpoint API Aktif:</h3>
        <ul class="endpoint-list">
            <li class="endpoint-item">
                <div>
                    <span class="method get">GET</span>
                    <span class="path">/api/home</span>
                </div>
                <a href="/api/home" target="_blank" style="color: #FF7A00; font-size: 13px; text-decoration: none; font-weight: 600;">Uji Endpoint &rarr;</a>
            </li>
            <li class="endpoint-item">
                <div>
                    <span class="method get">GET</span>
                    <span class="path">/api/products</span>
                </div>
                <a href="/api/products" target="_blank" style="color: #FF7A00; font-size: 13px; text-decoration: none; font-weight: 600;">Uji Endpoint &rarr;</a>
            </li>
            <li class="endpoint-item">
                <div>
                    <span class="method get">GET</span>
                    <span class="path">/api/categories</span>
                </div>
                <a href="/api/categories" target="_blank" style="color: #FF7A00; font-size: 13px; text-decoration: none; font-weight: 600;">Uji Endpoint &rarr;</a>
            </li>
            <li class="endpoint-item">
                <div>
                    <span class="method get">GET</span>
                    <span class="path">/api/products/p_01</span>
                </div>
                <a href="/api/products/p_01" target="_blank" style="color: #FF7A00; font-size: 13px; text-decoration: none; font-weight: 600;">Uji Endpoint &rarr;</a>
            </li>
            <li class="endpoint-item">
                <div>
                    <span class="method post">POST</span>
                    <span class="path">/api/auth/login</span>
                </div>
                <span style="font-size: 12px; color: #6B7280;">Autentikasi</span>
            </li>
            <li class="endpoint-item">
                <div>
                    <span class="method post">POST</span>
                    <span class="path">/api/orders</span>
                </div>
                <span style="font-size: 12px; color: #6B7280;">Transaksi & Checkout</span>
            </li>
        </ul>
    </div>
</body>
</html>

