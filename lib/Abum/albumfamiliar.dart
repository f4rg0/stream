import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'card_model.dart';

class AlbumFamiliar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cards App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterTts flutterTts = FlutterTts();
  List<CardItem> cards = [];

  void _speakName(String name) async {
    await flutterTts.setLanguage("es-ES");
    await flutterTts.setPitch(1.0);
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.speak(name);
  }

  void _addNewCard() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateCardPage()),
    );

    if (result != null && result is CardItem) {
      setState(() {
        cards.add(result);
      });
    }
  }

  void _deleteCard(int index) {
    setState(() {
      cards.removeAt(index);
    });
  }

  void _editCard(int index) async {
    final CardItem currentCard = cards[index];
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateCardPage(editingCard: currentCard),
      ),
    );

    if (result != null && result is CardItem) {
      setState(() {
        cards[index] = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Álbum Familiar'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.blue),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.white,
              Color(0xFFE8F4FD),
            ],
          ),
        ),
        child: cards.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_library, size: 64, color: Colors.blue),
                    SizedBox(height: 16),
                    Text(
                      'No hay Fotos',
                      style: TextStyle(fontSize: 18, color: Colors.blue),
                    ),
                    Text(
                      'Presiona el botón + para crear una',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Tus Fotos (${cards.length})',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: cards.length,
                      itemBuilder: (context, index) {
                        return _buildCardItem(cards[index], index);
                      },
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCard,
        child: Icon(Icons.add),
        tooltip: 'Crear nueva Foto',
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.blue, width: 2),
        ),
      ),
    );
  }

  Widget _buildCardItem(CardItem card, int index) {
    return GestureDetector(
      onTap: () => _speakName(card.name),
      onLongPress: () => _showOptionsDialog(index),
      child: Container(
        width: 160,
        margin: EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: _buildNeumorphicCard(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildNeumorphicImageContainer(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildCardImage(card.imagePath),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  card.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNeumorphicCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            offset: Offset(-6, -6),
            blurRadius: 12,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.15),
            offset: Offset(6, 6),
            blurRadius: 12,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            offset: Offset(3, 3),
            blurRadius: 8,
            spreadRadius: -2,
            blurStyle: BlurStyle.inner,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildNeumorphicImageContainer({required Widget child}) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.9),
            offset: Offset(-4, -4),
            blurRadius: 8,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            offset: Offset(4, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildCardImage(String imagePath) {
    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorImage();
        },
      );
    } else {
      return Image.file(
        File(imagePath),
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorImage();
        },
      );
    }
  }

  Widget _buildErrorImage() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.photo, color: Colors.blue),
    );
  }

  void _showOptionsDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                offset: Offset(-6, -6),
                blurRadius: 12,
              ),
              BoxShadow(
                color: Colors.blue.withOpacity(0.15),
                offset: Offset(6, 6),
                blurRadius: 12,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Opciones de Card',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  '¿Qué quieres hacer con esta card?',
                  style: TextStyle(color: Colors.blue),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNeumorphicButton(
                      text: 'Cancelar',
                      onPressed: () => Navigator.pop(context),
                      isPrimary: false,
                    ),
                    _buildNeumorphicButton(
                      text: 'Editar',
                      onPressed: () {
                        Navigator.pop(context);
                        _editCard(index);
                      },
                      isPrimary: true,
                    ),
                    _buildNeumorphicButton(
                      text: 'Eliminar',
                      onPressed: () {
                        _deleteCard(index);
                        Navigator.pop(context);
                      },
                      isPrimary: false,
                      isDelete: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNeumorphicButton({
    required String text,
    required VoidCallback onPressed,
    bool isPrimary = false,
    bool isDelete = false,
  }) {
    Color textColor = isDelete ? Colors.red : Colors.blue;
    Color shadowColor = isDelete ? Colors.red.withOpacity(0.3) : Colors.blue.withOpacity(0.3);
    
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.8),
              offset: Offset(-2, -2),
              blurRadius: 4,
            ),
            BoxShadow(
              color: shadowColor,
              offset: Offset(2, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class CreateCardPage extends StatefulWidget {
  final CardItem? editingCard;

  const CreateCardPage({Key? key, this.editingCard}) : super(key: key);

  @override
  _CreateCardPageState createState() => _CreateCardPageState();
}

class _CreateCardPageState extends State<CreateCardPage> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _selectedImage;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.editingCard != null;
    
    if (_isEditing) {
      _nameController.text = widget.editingCard!.name;
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      print('Error al seleccionar imagen: $e');
      _showErrorDialog('Error al seleccionar la imagen');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                offset: Offset(-6, -6),
                blurRadius: 12,
              ),
              BoxShadow(
                color: Colors.blue.withOpacity(0.15),
                offset: Offset(6, 6),
                blurRadius: 12,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Error',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(color: Colors.blue),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                _buildNeumorphicButton(
                  text: 'OK',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNeumorphicButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            offset: Offset(-3, -3),
            blurRadius: 6,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            offset: Offset(3, 3),
            blurRadius: 6,
          ),
        ],
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String _getImagePath() {
    if (_selectedImage != null) {
      return _selectedImage!.path;
    }
    if (_isEditing) {
      return widget.editingCard!.imagePath;
    }
    return '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar Foto' : 'Crear Nueva Foto',
          style: TextStyle(color: Colors.blue),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.blue),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.white,
              Color(0xFFE8F4FD),
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Para pantallas grandes, usar diseño horizontal
            if (constraints.maxWidth > 600) {
              return _buildHorizontalLayout();
            } else {
              return _buildVerticalLayout();
            }
          },
        ),
      ),
    );
  }

  Widget _buildHorizontalLayout() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Formulario a la izquierda
          Expanded(
            flex: 2,
            child: _buildFormSection(),
          ),
          SizedBox(width: 32),
          // Vista previa a la derecha
          Expanded(
            flex: 1,
            child: _buildPreviewSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalLayout() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFormSection(),
          SizedBox(height: 32),
          _buildPreviewSection(),
        ],
      ),
    );
  }

  Widget _buildFormSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Campo de nombre
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                offset: Offset(-4, -4),
                blurRadius: 8,
              ),
              BoxShadow(
                color: Colors.blue.withOpacity(0.15),
                offset: Offset(4, 4),
                blurRadius: 8,
              ),
            ],
          ),
          child: TextField(
            controller: _nameController,
            onChanged: (value) => setState(() {}), // Para actualizar la vista previa en tiempo real
            decoration: InputDecoration(
              labelText: 'Nombre de la Foto',
              labelStyle: TextStyle(color: Colors.blue),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
              hintText: 'Ingresa el nombre aquí...',
              hintStyle: TextStyle(color: Colors.blue.withOpacity(0.6)),
            ),
            style: TextStyle(color: Colors.blue),
            maxLength: 50,
          ),
        ),
        SizedBox(height: 24),
        
        // Selección de imagen
        Text(
          'Selecciona una imagen desde tu galería:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        SizedBox(height: 12),
        
        // Botón para seleccionar imagen
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                offset: Offset(-4, -4),
                blurRadius: 8,
              ),
              BoxShadow(
                color: Colors.blue.withOpacity(0.15),
                offset: Offset(4, 4),
                blurRadius: 8,
              ),
            ],
          ),
          child: TextButton.icon(
            onPressed: _pickImage,
            icon: Icon(Icons.photo_library, color: Colors.blue),
            label: Text(
              'Seleccionar imagen de galería',
              style: TextStyle(color: Colors.blue),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        SizedBox(height: 16),
        
        // Vista previa de imagen seleccionada
        _buildImageSelectionPreview(),
        SizedBox(height: 32),
        
        // Botón guardar
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                offset: Offset(-4, -4),
                blurRadius: 8,
              ),
              BoxShadow(
                color: Colors.blue.withOpacity(0.15),
                offset: Offset(4, 4),
                blurRadius: 8,
              ),
            ],
          ),
          child: TextButton(
            onPressed: _nameController.text.trim().isEmpty || 
                      (!_isEditing && _selectedImage == null) ||
                      (_isEditing && _selectedImage == null && widget.editingCard!.imagePath.isEmpty)
                ? null
                : () {
                    final card = CardItem(
                      name: _nameController.text.trim(),
                      imagePath: _getImagePath(),
                    );
                    Navigator.pop(context, card);
                  },
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: _nameController.text.trim().isEmpty || 
                             (!_isEditing && _selectedImage == null) ||
                             (_isEditing && _selectedImage == null && widget.editingCard!.imagePath.isEmpty)
                  ? Colors.grey.withOpacity(0.3)
                  : Colors.white,
            ),
            child: Text(
              _isEditing ? 'Actualizar Foto' : 'Guardar Foto',
              style: TextStyle(
                fontSize: 16,
                color: _nameController.text.trim().isEmpty || 
                       (!_isEditing && _selectedImage == null) ||
                       (_isEditing && _selectedImage == null && widget.editingCard!.imagePath.isEmpty)
                    ? Colors.grey
                    : Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewSection() {
    return Column(
      children: [
        Text(
          'Vista Previa:',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        SizedBox(height: 16),
        
        // Tarjeta de vista previa con neumorfismo
        _buildNeumorphicPreviewCard(),
        SizedBox(height: 16),
        
        Text(
          'Así se verá tu tarjeta',
          style: TextStyle(
            fontSize: 14,
            color: Colors.blue,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildNeumorphicPreviewCard() {
    return Container(
      width: 180,
      height: 220,
      margin: EdgeInsets.symmetric(vertical: 16),
      child: _buildNeumorphicCard(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Contenedor de imagen con neumorfismo
              _buildNeumorphicImageContainer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildPreviewCardImage(),
                ),
              ),
              SizedBox(height: 16),
              Text(
                _nameController.text.trim().isEmpty ? 'Nombre de ejemplo' : _nameController.text.trim(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewCardImage() {
    if (_selectedImage != null) {
      return Image.file(
        File(_selectedImage!.path),
        width: 80,
        height: 80,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPreviewErrorImage();
        },
      );
    }
    
    if (_isEditing && widget.editingCard!.imagePath.isNotEmpty) {
      return widget.editingCard!.imagePath.startsWith('assets/')
          ? Image.asset(
              widget.editingCard!.imagePath,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildPreviewErrorImage();
              },
            )
          : Image.file(
              File(widget.editingCard!.imagePath),
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildPreviewErrorImage();
              },
            );
    }
    
    return _buildPreviewErrorImage();
  }

  Widget _buildPreviewErrorImage() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.photo, size: 40, color: Colors.blue),
    );
  }

  Widget _buildImageSelectionPreview() {
    if (_selectedImage != null) {
      return Column(
        children: [
          Text(
            'Imagen seleccionada:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          SizedBox(height: 8),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.8),
                  offset: Offset(-6, -6),
                  blurRadius: 12,
                ),
                BoxShadow(
                  color: Colors.blue.withOpacity(0.15),
                  offset: Offset(6, 6),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(_selectedImage!.path),
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPreviewError();
                },
              ),
            ),
          ),
        ],
      );
    }
    
    if (_isEditing && widget.editingCard!.imagePath.isNotEmpty) {
      return Column(
        children: [
          Text(
            'Imagen actual:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          SizedBox(height: 8),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.8),
                  offset: Offset(-6, -6),
                  blurRadius: 12,
                ),
                BoxShadow(
                  color: Colors.blue.withOpacity(0.15),
                  offset: Offset(6, 6),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: widget.editingCard!.imagePath.startsWith('assets/')
                  ? Image.asset(
                      widget.editingCard!.imagePath,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPreviewError();
                      },
                    )
                  : Image.file(
                      File(widget.editingCard!.imagePath),
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPreviewError();
                      },
                    ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Selecciona una nueva imagen para cambiar',
            style: TextStyle(fontSize: 12, color: Colors.blue),
          ),
        ],
      );
    }
    
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            offset: Offset(-4, -4),
            blurRadius: 8,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.15),
            offset: Offset(4, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.photo, size: 40, color: Colors.blue),
          SizedBox(height: 8),
          Text(
            'No se ha seleccionado ninguna imagen',
            style: TextStyle(color: Colors.blue, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewError() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(Icons.photo, size: 40, color: Colors.blue),
    );
  }

  Widget _buildNeumorphicImageContainer({required Widget child}) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.9),
            offset: Offset(-4, -4),
            blurRadius: 8,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            offset: Offset(4, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildNeumorphicCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            offset: Offset(-6, -6),
            blurRadius: 12,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.15),
            offset: Offset(6, 6),
            blurRadius: 12,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            offset: Offset(3, 3),
            blurRadius: 8,
            spreadRadius: -2,
            blurStyle: BlurStyle.inner,
          ),
        ],
      ),
      child: child,
    );
  }
}