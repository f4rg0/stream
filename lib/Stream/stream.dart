
import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const WachaApp());
}

class WachaApp extends StatelessWidget {
  const WachaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wacha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'SF Pro',
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _handleLogin() {
    if (_emailController.text.isNotEmpty && _passwordController.text.isNotEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF9FAFB), Colors.white, Color(0xFFF3F4F6)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Branding
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF9333EA), Color(0xFFDB2777), Color(0xFFDC2626)],
                    ).createShader(bounds),
                    child: const Text(
                      'WACHA',
                      style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tu plataforma de entretenimiento completa',
                    style: TextStyle(fontSize: 20, color: Color(0xFF374151)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  
                  // Categories Icons
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: const [
                      _CategoryBadge(icon: Icons.school, label: 'Educación', color: Color(0xFF3B82F6)),
                      _CategoryBadge(icon: Icons.music_note, label: 'Música', color: Color(0xFF9333EA)),
                      _CategoryBadge(icon: Icons.movie, label: 'Películas', color: Color(0xFFF97316)),
                      _CategoryBadge(icon: Icons.tv, label: 'Series', color: Color(0xFF10B981)),
                    ],
                  ),
                  const SizedBox(height: 48),
                  
                  // Login Card
                  Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.5)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const Text(
                                'Iniciar Sesión',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Accede a todo el contenido',
                                style: TextStyle(color: Color(0xFF6B7280)),
                              ),
                              const SizedBox(height: 24),
                              
                              // Email Input
                              TextField(
                                controller: _emailController,
                                decoration: InputDecoration(
                                  hintText: 'Email o usuario',
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.6),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Color(0xFF9333EA), width: 2),
                                  ),
                                ),
                                onSubmitted: (_) => _handleLogin(),
                              ),
                              const SizedBox(height: 16),
                              
                              // Password Input
                              TextField(
                                controller: _passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  hintText: 'Contraseña',
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.6),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Color(0xFF9333EA), width: 2),
                                  ),
                                ),
                                onSubmitted: (_) => _handleLogin(),
                              ),
                              const SizedBox(height: 24),
                              
                              // Login Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _handleLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Ink(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF9333EA), Color(0xFFDB2777)],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Container(
                                      alignment: Alignment.center,
                                      child: const Text(
                                        'Entrar a Wacha',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Usa cualquier email y contraseña',
                                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _CategoryBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Color(0xFF6B7280))),
      ],
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentCategory = 0;
  late AnimationController _animationController;

  final List<CategoryData> categories = [
    CategoryData(
      id: 'education',
      icon: Icons.school,
      title: 'Educación',
      subtitle: 'Aprende algo nuevo cada día',
      colors: const [Color(0xFF60A5FA), Color(0xFF06B6D4)],
      bgColors: const [Color(0xFFDBEAFE), Color(0xFFCFFAFE)],
      items: [
        ContentItem(
          title: 'Desarrollo Web Full Stack',
          subtitle: 'Carlos Méndez',
          info: '12 horas',
          rating: '4.9',
          extra: '2.5K estudiantes',
        ),
        ContentItem(
          title: 'Diseño UX/UI Profesional',
          subtitle: 'Ana García',
          info: '8 horas',
          rating: '4.8',
          extra: '1.8K estudiantes',
        ),
        ContentItem(
          title: 'Marketing Digital Avanzado',
          subtitle: 'Luis Torres',
          info: '10 horas',
          rating: '4.7',
          extra: '3.2K estudiantes',
        ),
        ContentItem(
          title: 'Inteligencia Artificial',
          subtitle: 'María Sánchez',
          info: '15 horas',
          rating: '4.9',
          extra: '4.1K estudiantes',
        ),
      ],
    ),
    CategoryData(
      id: 'music',
      icon: Icons.music_note,
      title: 'Música MP3',
      subtitle: 'La mejor música para cada momento',
      colors: const [Color(0xFFA78BFA), Color(0xFFEC4899)],
      bgColors: const [Color(0xFFEDE9FE), Color(0xFFFCE7F3)],
      items: [
        ContentItem(
          title: 'Top Hits 2024',
          subtitle: 'Varios Artistas',
          info: '50 canciones',
          rating: '4.9',
          extra: '2.1M reproducciones',
        ),
        ContentItem(
          title: 'Rock Clásico',
          subtitle: 'Colección Premium',
          info: '100 canciones',
          rating: '4.8',
          extra: '1.5M reproducciones',
        ),
        ContentItem(
          title: 'Jazz Nocturno',
          subtitle: 'Jazz Masters',
          info: '75 canciones',
          rating: '4.7',
          extra: '980K reproducciones',
        ),
        ContentItem(
          title: 'Electrónica Mix',
          subtitle: 'DJ Selection',
          info: '120 canciones',
          rating: '4.8',
          extra: '1.8M reproducciones',
        ),
      ],
    ),
    CategoryData(
      id: 'movies',
      icon: Icons.movie,
      title: 'Películas',
      subtitle: 'El mejor cine en tu pantalla',
      colors: const [Color(0xFFFB923C), Color(0xFFEF4444)],
      bgColors: const [Color(0xFFFFEDD5), Color(0xFFFEE2E2)],
      items: [
        ContentItem(
          title: 'El Reino Oscuro',
          subtitle: 'James Cameron',
          info: '2h 30m',
          rating: '4.9',
          extra: 'Año: 2024',
        ),
        ContentItem(
          title: 'Horizonte Infinito',
          subtitle: 'Christopher Nolan',
          info: '2h 15m',
          rating: '4.7',
          extra: 'Año: 2024',
        ),
        ContentItem(
          title: 'Ciudad de Sombras',
          subtitle: 'Denis Villeneuve',
          info: '2h 05m',
          rating: '4.8',
          extra: 'Año: 2023',
        ),
        ContentItem(
          title: 'La Última Misión',
          subtitle: 'Ridley Scott',
          info: '2h 20m',
          rating: '4.9',
          extra: 'Año: 2024',
        ),
      ],
    ),
    CategoryData(
      id: 'series',
      icon: Icons.tv,
      title: 'Series',
      subtitle: 'Historias que te atraparán',
      colors: const [Color(0xFF34D399), Color(0xFF10B981)],
      bgColors: const [Color(0xFFD1FAE5), Color(0xFFA7F3D0)],
      items: [
        ContentItem(
          title: 'Voces del Pasado',
          subtitle: 'HBO Original',
          info: '3 temporadas',
          rating: '4.9',
          extra: 'Año: 2024',
        ),
        ContentItem(
          title: 'El Detective',
          subtitle: 'Netflix Original',
          info: '2 temporadas',
          rating: '4.8',
          extra: 'Año: 2023',
        ),
        ContentItem(
          title: 'Secretos de Familia',
          subtitle: 'Amazon Prime',
          info: '4 temporadas',
          rating: '4.7',
          extra: 'Año: 2022',
        ),
        ContentItem(
          title: 'Código Rojo',
          subtitle: 'Apple TV+',
          info: '2 temporadas',
          rating: '4.9',
          extra: 'Año: 2024',
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToCategory(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: categories[_currentCategory].bgColors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Navbar
              _buildNavBar(),
              
              // Category Dots
              _buildCategoryDots(),
              
              // PageView with Categories
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentCategory = index;
                    });
                  },
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return _buildCategoryPage(categories[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF9333EA), Color(0xFFDB2777), Color(0xFFDC2626)],
                ).createShader(bounds),
                child: const Text(
                  'WACHA',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.search, color: Color(0xFF6B7280)),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: Color(0xFF6B7280)),
                    onPressed: () {},
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF9333EA), Color(0xFFDB2777)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDots() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(categories.length, (index) {
          return GestureDetector(
            onTap: () => _navigateToCategory(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentCategory == index ? 48 : 12,
              height: 12,
              decoration: BoxDecoration(
                gradient: _currentCategory == index
                    ? LinearGradient(colors: categories[index].colors)
                    : null,
                color: _currentCategory == index ? null : const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCategoryPage(CategoryData category) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Category Header
          Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: category.colors),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(category.icon, color: Colors.white, size: 40),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.title,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            category.subtitle,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Content Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: category.items.length,
            itemBuilder: (context, index) {
              return _buildContentCard(category.items[index]);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildContentCard(ContentItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Container
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.grey.shade300,
                            Colors.grey.shade400,
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_outline,
                          size: 48,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add, size: 16),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.favorite_border, size: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content Info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            item.rating,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.access_time, size: 12, color: Color(0xFF6B7280)),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              item.info,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryData {
  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final List<Color> bgColors;
  final List<ContentItem> items;

  CategoryData({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.bgColors,
    required this.items,
  });
}

class ContentItem {
  final String title;
  final String subtitle;
  final String info;
  final String rating;
  final String extra;

  ContentItem({
    required this.title,
    required this.subtitle,
    required this.info,
    required this.rating,
    required this.extra,
  });
}
// NOTA: Debes agregar esta línea en tu archivo pubspec.yaml:
// dependencies:
//   flutter:
//     sdk: flutter
//
// Y asegúrate de importar dart:ui para BackdropFilter: importar dart:ui para BackdropFilter:
