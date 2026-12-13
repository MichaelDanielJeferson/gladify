import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../button/btn_inkwell.dart';

class CustomImagePicker extends StatefulWidget {
  final double width;
  final double height;
  final String? initialImage;
  final String? label;
  final Function(File?)? onImageSelected;
  final bool useButton;

  const CustomImagePicker({
    Key? key,
    this.width = 120,
    this.height = 120,
    this.initialImage,
    this.label,
    this.onImageSelected,
    this.useButton = false,
  }) : super(key: key);

  @override
  State<CustomImagePicker> createState() => _CustomImagePickerState();
}

class _CustomImagePickerState extends State<CustomImagePicker> {
  File? _image;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });

      widget.onImageSelected?.call(_image);
    }
  }

  ImageProvider _getProfileImage() {
    if (_image != null) {
      return FileImage(_image!);
    }

    if (widget.initialImage != null &&
        widget.initialImage!.isNotEmpty) {
      return NetworkImage(widget.initialImage!);
    }

    return const AssetImage('images/null.png');
  }

  @override
  Widget build(BuildContext context) {
    return BtnInkwell(
      onTap: _pickImage,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: widget.width / 2,
            backgroundImage: _getProfileImage(),
            backgroundColor: const Color(0xFF383838),
          ),
          Positioned(
            bottom: 5,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}




// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import '../text/app_text_style.dart';
// import '../button/btn_inkwell.dart';

// enum ImagePickerType {
//   profile,
//   product,
//   background,
// }

// class CustomImagePicker extends StatefulWidget {
//   final double width;
//   final double height;
//   final String? initialImage;
//   final String? label;
//   final Function(File?)? onImageSelected;
//   // Callback tambahan untuk mengembalikan list gambar produk (opsional)
//   final Function(List<File>)? onProductImagesSelected; 
//   final ImagePickerType type;
//   final bool useButton;

//   const CustomImagePicker({
//     Key? key,
//     this.width = 120,
//     this.height = 120,
//     this.initialImage,
//     this.label,
//     this.onImageSelected,
//     this.onProductImagesSelected,
//     this.type = ImagePickerType.profile,
//     this.useButton = false,
//   }) : super(key: key);

//   @override
//   State<CustomImagePicker> createState() => _CustomImagePickerState();
// }

// class _CustomImagePickerState extends State<CustomImagePicker> {
//   List<File> _productImages = [];
//   File? _image;
//   File? _backgroundImage; // <-- 2. Variabel status untuk menyimpan 1 gambar background

//   // Method untuk mengambil single image (Profile & Background)
//   Future<void> _pickSingleImage(bool isBackground) async {
//     final pickedFile = await ImagePicker().pickImage(
//       source: ImageSource.gallery,
//     );
//     if (pickedFile != null) {
//       setState(() {
//         if (isBackground) {
//           _backgroundImage = File(pickedFile.path);
//         } else {
//           _image = File(pickedFile.path);
//         }
//       });
      
//       // Kirim data via callback ke parent widget
//       if (isBackground) {
//         widget.onImageSelected?.call(_backgroundImage);
//       } else {
//         widget.onImageSelected?.call(_image);
//       }
//     }
//   }

//   // Fallback / logic gambar profil
//   ImageProvider _getProfileImage() {
//     if (_image != null) {
//       return FileImage(_image!);
//     }
//     if (widget.initialImage != null && widget.initialImage!.isNotEmpty) {
//       return NetworkImage(widget.initialImage!);
//     }
//     return const AssetImage('images/null.png');
//   }

//   Widget _buildProfilePicker() {
//     return BtnInkwell(
//       onTap: () => _pickSingleImage(false),
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           CircleAvatar(
//             radius: widget.width / 2,
//             backgroundImage: _getProfileImage(),
//             backgroundColor: const Color(0xFF383838),
//           ),
//           Positioned(
//             bottom: 5,
//             child: Container(
//               padding: const EdgeInsets.all(6),
//               decoration: const BoxDecoration(
//                 color: Colors.black,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(
//                 Icons.camera_alt,
//                 color: Colors.white,
//                 size: 20,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _pickProductImages() async {
//     final pickedFiles = await ImagePicker().pickMultiImage();

//     if (pickedFiles.isNotEmpty) {
//       setState(() {
//         _productImages.addAll(
//           pickedFiles.map((e) => File(e.path)),
//         );
//       });
//       widget.onProductImagesSelected?.call(_productImages);
//     }
//   }

//   Widget _buildProductPicker() {
//     if (_productImages.isEmpty) {
//       return BtnInkwell(
//         onTap: _pickProductImages,
//         child: Container(
//           width: widget.width,
//           height: widget.height,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             color: const Color(0xFF181818),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: const [
//               Icon(
//                 Icons.image,
//                 size: 35,
//                 color: Colors.grey,
//               ),
//               Text(
//                 'Tambah gambar produk',
//                 style: AppTextStyle.text15gray,
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return SizedBox(
//       height: 120,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: _productImages.length + 1,
//         itemBuilder: (context, index) {
//           if (index == _productImages.length) {
//             return Padding(
//               padding: const EdgeInsets.only(right: 10),
//               child: BtnInkwell(
//                 onTap: _pickProductImages,
//                 child: Container(
//                   width: 100,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF181818),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: const Icon(
//                     Icons.add,
//                     size: 40,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             );
//           }

//           return Padding(
//             padding: const EdgeInsets.only(right: 10),
//             child: Stack(
//               children: [
//                 Container(
//                   width: 100,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(12),
//                     image: DecorationImage(
//                       image: FileImage(_productImages[index]),
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   top: 5,
//                   right: 5,
//                   child: BtnInkwell(
//                     onTap: () {
//                       setState(() {
//                         _productImages.removeAt(index);
//                       });
//                       widget.onProductImagesSelected?.call(_productImages);
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: const BoxDecoration(
//                         color: Colors.black54,
//                         shape: BoxShape.circle,
//                       ),
//                       child: const Icon(
//                         Icons.close,
//                         color: Colors.white,
//                         size: 16,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   // <-- 3. Widget baru untuk Picker Background (Hanya 1 Gambar)
//   Widget _buildBackgroundPicker() {
//     // Kondisi jika gambar belum dipilih/kosong
//     if (_backgroundImage == null) {
//       return BtnInkwell(
//         onTap: () => _pickSingleImage(true),
//         child: Container(
//           width: widget.width,
//           height: widget.height,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             color: const Color(0xFF181818),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.wallpaper, // Mengubah icon agar lebih relevan dengan background
//                 size: 35,
//                 color: Colors.grey,
//               ),
//               Text(
//                 widget.label ?? 'Tambah gambar background',
//                 style: AppTextStyle.text15gray,
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     // Kondisi jika gambar background sudah dipilih
//     return Stack(
//       children: [
//         Container(
//           width: widget.width,
//           height: widget.height,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             image: DecorationImage(
//               image: FileImage(_backgroundImage!),
//               fit: BoxFit.cover,
//             ),
//           ),
//         ),
//         // Tombol hapus gambar background
//         Positioned(
//           top: 8,
//           right: 8,
//           child: BtnInkwell(
//             onTap: () {
//               setState(() {
//                 _backgroundImage = null;
//               });
//               widget.onImageSelected?.call(null);
//             },
//             child: Container(
//               padding: const EdgeInsets.all(6),
//               decoration: const BoxDecoration(
//                 color: Colors.black54,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(
//                 Icons.close,
//                 color: Colors.white,
//                 size: 18,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     switch (widget.type) {
//       case ImagePickerType.product:
//         return _buildProductPicker();
//       case ImagePickerType.background:
//         return _buildBackgroundPicker();
//       case ImagePickerType.profile:
//       default:
//         return _buildProfilePicker();
//     }
//   }
// }