<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}" class="scroll-smooth">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Planzy — Quản lý lịch trình thông minh</title>
    
    <!-- Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=Outfit:wght@500;600;700;800&display=swap" rel="stylesheet">
    
    <!-- Tailwind CSS -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            darkMode: 'class',
            theme: {
                extend: {
                    fontFamily: {
                        sans: ['Plus Jakarta Sans', 'sans-serif'],
                        display: ['Outfit', 'sans-serif'],
                    },
                    colors: {
                        primary: '#14b8a6', // Teal 500
                        accent: '#2dd4bf', // Teal 400
                        dark: '#020617', // Deep Slate
                        surface: '#0f172a', // Slate 900
                    },
                    animation: {
                        'pulse-slow': 'pulse 4s cubic-bezier(0.4, 0, 0.6, 1) infinite',
                        'float': 'float 6s ease-in-out infinite',
                        'glow': 'glow 3s ease-in-out infinite',
                    },
                    keyframes: {
                        float: {
                            '0%, 100%': { transform: 'translateY(0)' },
                            '50%': { transform: 'translateY(-15px)' }
                        },
                        glow: {
                            '0%, 100%': { opacity: 0.3, transform: 'scale(1)' },
                            '50%': { opacity: 0.6, transform: 'scale(1.1)' }
                        }
                    }
                }
            }
        }
    </script>
    <style>
        body { background-color: #020617; color: #f1f5f9; font-family: 'Plus Jakarta Sans', sans-serif; overflow-x: hidden; }
        .font-display { font-family: 'Outfit', sans-serif; }
        
        /* Grid Background */
        .bg-grid {
            background-size: 40px 40px;
            background-image: linear-gradient(to right, rgba(255,255,255,0.02) 1px, transparent 1px),
                              linear-gradient(to bottom, rgba(255,255,255,0.02) 1px, transparent 1px);
        }

        .hero-glow {
            position: absolute; top: 0; left: 50%; transform: translateX(-50%);
            width: 1000px; height: 600px;
            background: radial-gradient(circle, rgba(20, 184, 166, 0.15) 0%, transparent 70%);
            pointer-events: none; z-index: 0; filter: blur(60px);
        }

        .glass-nav {
            background: rgba(2, 6, 23, 0.8);
            backdrop-filter: blur(12px);
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
        }

        .text-gradient {
            background: linear-gradient(135deg, #fff 30%, #14b8a6 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .card-premium {
            background: linear-gradient(135deg, rgba(255,255,255,0.03) 0%, rgba(255,255,255,0.01) 100%);
            border: 1px solid rgba(255,255,255,0.08);
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .card-premium:hover {
            border-color: rgba(20, 184, 166, 0.4);
            background: rgba(255,255,255,0.05);
            transform: translateY(-5px);
        }

        .btn-glow {
            position: relative; overflow: hidden;
            background: #14b8a6; color: #020617;
            transition: all 0.3s ease;
        }
        .btn-glow:hover {
            box-shadow: 0 0 25px rgba(20, 184, 166, 0.5);
            transform: scale(1.05);
        }

        .mock-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.1);
            backdrop-filter: blur(10px);
        }
    </style>
</head>
<body class="antialiased selection:bg-primary/30">

    <div class="fixed top-0 left-0 w-0 h-1 bg-primary z-[60] transition-all duration-300" id="scroll-progress"></div>
    <div class="fixed inset-0 bg-grid -z-10"></div>
    <div class="hero-glow animate-pulse-slow"></div>

    <!-- Navigation -->
    <header class="fixed top-0 inset-x-0 z-50 glass-nav">
        <nav class="max-w-7xl mx-auto px-6 h-20 flex items-center justify-between">
            <div class="flex items-center gap-3">
                <div class="w-10 h-10 bg-primary rounded-xl flex items-center justify-center shadow-lg shadow-primary/30">
                    <svg class="w-6 h-6 text-dark" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="3"><path d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/></svg>
                </div>
                <span class="text-2xl font-black font-display tracking-tighter uppercase">Planzy</span>
            </div>
            
            <div class="hidden lg:flex items-center gap-12 text-[10px] font-black tracking-[0.2em] text-white/40 uppercase">
                <a href="#features" class="hover:text-primary transition-colors">Tính năng</a>
                <a href="#how-it-works" class="hover:text-primary transition-colors">Quy trình</a>
                <a href="#download" class="hover:text-primary transition-colors">Tải xuống</a>
            </div>

            <div class="flex items-center gap-4">
                @if (Route::has('login'))
                    @auth
                        <a href="{{ url('/dashboard') }}" class="text-xs font-bold text-primary">DASHBOARD</a>
                    @else
                        <a href="{{ route('login') }}" class="text-xs font-bold text-white/50 hover:text-white transition-colors uppercase">Login</a>
                        <a href="{{ route('register') }}" class="px-6 py-2.5 btn-glow rounded-full text-xs font-black uppercase">Get Started</a>
                    @endauth
                @endif
            </div>
        </nav>
    </header>

    <!-- Hero Section -->
    <section class="relative pt-48 pb-32 px-6">
        <div class="max-w-7xl mx-auto flex flex-col items-center text-center">
            <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-primary/10 border border-primary/20 mb-10">
                <span class="w-2 h-2 rounded-full bg-primary animate-pulse"></span>
                <span class="text-[10px] font-black tracking-widest text-primary uppercase">Phiên bản ổn định 1.0.0</span>
            </div>
            
            <h1 class="text-5xl md:text-8xl font-black font-display leading-[0.9] mb-10 tracking-tighter text-gradient">
                Quản lý thời gian <br/>
                <span class="italic font-light">Tối ưu hiệu suất</span>
            </h1>
            
            <p class="text-lg md:text-xl text-slate-400 max-w-2xl mb-16 leading-relaxed font-light">
                Hệ thống trợ lý lịch trình thông minh tích hợp thống kê thu nhập. Thiết kế hiện đại, hoạt động mượt mà và bảo mật tuyệt đối.
            </p>
            
            <div class="flex flex-col sm:flex-row gap-6 mb-24">
                <a href="/downloads/trolylich.apk" class="px-12 py-5 btn-glow rounded-2xl font-black text-lg shadow-2xl flex items-center gap-3">
                    <svg class="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M17.523 15.341l3.03 5.304-1.739.993-3.03-5.303a8.947 8.947 0 0 1-3.784.856 8.947 8.947 0 0 1-3.784-.856l-3.03 5.303-1.739-.993 3.03-5.304A8.966 8.966 0 0 1 3 8.991C3 4.025 7.036 0 12 0s9 4.025 9 8.991a8.966 8.966 0 0 1-3.477 6.35zM12 1.998c-3.86 0-7 3.136-7 6.993a6.99 6.99 0 0 0 6.991 6.993 6.99 6.99 0 0 0 6.991-6.993c0-3.857-3.14-6.993-7-6.993zM8.5 8.991a1 1 0 1 1 2 0 1 1 0 0 1-2 0zm5 0a1 1 0 1 1 2 0 1 1 0 0 1-2 0z"/></svg>
                    Tải APK Android
                </a>
                <a href="/web/index.html" class="px-12 py-5 border border-white/10 hover:bg-white/5 rounded-2xl font-black text-lg transition-all flex items-center gap-3">
                    Bản Web App
                </a>
            </div>

            <!-- CSS-based Abstract Mockup -->
            <div class="relative w-full max-w-4xl h-[400px] mt-10 perspective-1000">
                <div class="absolute inset-0 flex items-center justify-center">
                    <div class="w-[300px] h-[500px] bg-dark border-8 border-slate-800 rounded-[3rem] shadow-2xl relative overflow-hidden animate-float">
                        <div class="absolute top-0 inset-x-0 h-6 bg-slate-800 rounded-b-2xl z-20"></div>
                        <!-- Mock App Content -->
                        <div class="p-6 pt-10">
                            <div class="h-4 w-32 bg-primary/20 rounded mb-8"></div>
                            <div class="space-y-4">
                                @for($i=0; $i<4; $i++)
                                    <div class="mock-card p-4 rounded-2xl border border-white/5">
                                        <div class="h-2 w-24 bg-white/10 rounded mb-2"></div>
                                        <div class="h-2 w-40 bg-white/5 rounded"></div>
                                    </div>
                                @endfor
                            </div>
                        </div>
                    </div>
                    <!-- Floating Stats Card -->
                    <div class="absolute top-20 right-10 md:right-20 mock-card p-6 rounded-3xl border-primary/30 shadow-2xl animate-float delay-100 hidden sm:block">
                        <p class="text-[10px] text-primary font-black mb-1">THU NHẬP</p>
                        <p class="text-2xl font-black">+ 12.500.000đ</p>
                    </div>
                    <!-- Floating Schedule Card -->
                    <div class="absolute bottom-20 left-10 md:left-20 mock-card p-6 rounded-3xl border-white/10 shadow-2xl animate-float delay-200 hidden sm:block">
                        <p class="text-[10px] text-white/40 font-black mb-1">TIẾP THEO</p>
                        <p class="text-lg font-bold">18:30 - Đi học</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- How It Works -->
    <section id="how-it-works" class="py-32 px-6">
        <div class="max-w-7xl mx-auto">
            <div class="mb-20">
                <h2 class="text-4xl md:text-6xl font-black font-display tracking-tighter uppercase mb-4">Quy trình <br/>vận hành</h2>
                <div class="w-20 h-1.5 bg-primary"></div>
            </div>
            
            <div class="grid md:grid-cols-3 gap-10">
                @php
                    $steps = [
                        ['Lên lịch', 'Xây dựng danh sách các hoạt động học tập, làm việc và sự kiện cá nhân.'],
                        ['Tính lương', 'Hệ thống tự động liên kết ca làm việc với mức lương tương ứng.'],
                        ['Báo cáo', 'Xem số liệu thống kê trực quan về hiệu suất và tài chính mỗi ngày.']
                    ];
                @endphp
                @foreach($steps as $index => $step)
                    <div class="card-premium p-10 rounded-[2.5rem]">
                        <span class="text-6xl font-black text-primary/10 block mb-6">0{{ $index + 1 }}</span>
                        <h3 class="text-2xl font-bold mb-4 font-display">{{ $step[0] }}</h3>
                        <p class="text-slate-400 font-light leading-relaxed">{{ $step[1] }}</p>
                    </div>
                @endforeach
            </div>
        </div>
    </section>

    <!-- Features -->
    <section id="features" class="py-32 px-6 bg-white/[0.02] border-y border-white/5">
        <div class="max-w-7xl mx-auto grid md:grid-cols-2 gap-8">
            <div class="card-premium p-12 rounded-[3rem]">
                <div class="w-12 h-12 bg-primary/20 rounded-xl flex items-center justify-center mb-8 text-primary">
                    <svg class="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path d="M12 18h.01M8 21h8a2 2 0 002-2V5a2 2 0 00-2-2H8a2 2 0 00-2 2v14a2 2 0 002 2z"/></svg>
                </div>
                <h3 class="text-2xl font-bold mb-4 font-display">Đa nền tảng</h3>
                <p class="text-slate-400 font-light leading-relaxed">Sử dụng mượt mà trên cả điện thoại Android và trình duyệt Web. Dữ liệu đồng bộ tức thì.</p>
            </div>
            <div class="card-premium p-12 rounded-[3rem]">
                <div class="w-12 h-12 bg-primary/20 rounded-xl flex items-center justify-center mb-8 text-primary">
                    <svg class="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path d="M13 10V3L4 14h7v7l9-11h-7z"/></svg>
                </div>
                <h3 class="text-2xl font-bold mb-4 font-display">Offline First</h3>
                <p class="text-slate-400 font-light leading-relaxed">Ưu tiên trải nghiệm người dùng ngay cả khi không có mạng. Dữ liệu lưu trữ an toàn trên thiết bị.</p>
            </div>
        </div>
    </section>

    <!-- CTA -->
    <section id="download" class="py-48 px-6 text-center">
        <h2 class="text-5xl md:text-8xl font-black font-display mb-16 tracking-tighter uppercase">Sẵn sàng <br/><span class="text-primary">Bắt đầu?</span></h2>
        <div class="flex flex-col sm:flex-row gap-6 justify-center">
            <a href="/downloads/trolylich.apk" class="px-12 py-5 btn-glow rounded-full font-black text-xl">DOWNLOAD APK</a>
            <a href="/web/index.html" class="px-12 py-5 border border-white/10 hover:bg-white/5 rounded-full font-black text-xl">OPEN WEB APP</a>
        </div>
    </section>

    <!-- Footer -->
    <footer class="py-20 border-t border-white/5 text-center">
        <p class="text-[10px] font-black tracking-[0.5em] text-white/20 uppercase">© 2026 Planzy Systems • All Rights Reserved</p>
    </footer>

    <script>
        // Scroll Progress
        window.addEventListener('scroll', () => {
            const winScroll = document.body.scrollTop || document.documentElement.scrollTop;
            const height = document.documentElement.scrollHeight - document.documentElement.clientHeight;
            const scrolled = (winScroll / height) * 100;
            document.getElementById("scroll-progress").style.width = scrolled + "%";
        });
    </script>
</body>
</html>
