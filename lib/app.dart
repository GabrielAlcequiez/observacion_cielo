import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'config/app_config.dart';
import 'screens/ajustes_screen.dart';
import 'screens/observaciones/lista_screen.dart';
import 'screens/perfil/acerca_de_screen.dart';
import 'services/ajustes_service.dart';
import 'theme/app_theme.dart';

/// Raíz de la aplicación: temas, idioma (es_DO) y navegación principal.
class CieloApp extends StatelessWidget {
  const CieloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AjustesService.instance.tema,
      builder: (_, modo, _) => MaterialApp(
        title: AppConfig.nombreCompleto,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dia,
        darkTheme: AppTheme.noche,
        themeMode: modo,
        locale: const Locale('es', 'DO'),
        supportedLocales: const [Locale('es', 'DO'), Locale('es')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const InicioScreen(),
      ),
    );
  }
}

/// Contenedor con la barra de navegación inferior (3 secciones).
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indice,
        children: [
          const ListaScreen(),
          const AcercaDeScreen(),
          AjustesScreen(onBorrado: () => setState(() => _indice = 0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: 'Observaciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Acerca de',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
