import 'package:flutter/material.dart';
import '../text/app_text_style.dart';
import 'btn_icon.dart';
import 'btn_mini.dart';

class BtnLooping extends StatefulWidget {
  final List<IconData>? icons;
  final List<String>? texts;
  final List<Widget> pages;
  final List<int>? numbers;
  final IconData? textIcons;
  final double topBarHeight;
  final bool btnIcon;
  final bool btnTxt;
  final int initialIndex;

  const BtnLooping({
    super.key,
    this.icons,
    this.texts,
    required this.pages,
    this.textIcons,
    this.topBarHeight = 40,
    this.btnIcon = false,
    this.btnTxt = false,
    this.numbers,
    this.initialIndex = 0,
  });

  @override
  State<BtnLooping> createState() => _BtnLoopingState();
}

class _BtnLoopingState extends State<BtnLooping> {
  late final PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _pageController = PageController(
      initialPage: widget.initialIndex,
    );
    _pageController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  int get itemCount {
    if (widget.btnIcon) {
      return widget.icons?.length ?? 0;
    }
    if (widget.btnTxt) {
      return widget.texts?.length ?? 0;
    }
    return 0;
  }

  void _onItemTap(int index) {
    if (index < 0 || index >= widget.pages.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildTopBar() {
    return SizedBox(
      height: widget.topBarHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (itemCount == 0) {
            return const SizedBox.shrink();
          }
          final itemWidth = constraints.maxWidth / itemCount;
          final double page = _pageController.hasClients
              ? (_pageController.page ?? _selectedIndex.toDouble())
              : _selectedIndex.toDouble();
          return Stack(
            children: [
              if (widget.btnIcon && widget.icons != null)
                Row(
                  children: List.generate(
                    widget.icons!.length,
                    (index) {
                      final isSelected = _selectedIndex == index;
                      return Expanded(
                        child: BtnIcon(
                          onPressed: () => _onItemTap(index),
                          icon: widget.icons![index],
                          size: 20,
                          color: isSelected
                              ? Colors.white
                              : Colors.white54,
                        ),
                      );
                    },
                  ),
                ),
              if (widget.btnTxt && widget.texts != null)
                Row(
                  children: List.generate(
                    widget.texts!.length,
                    (index) {
                      final isSelected = _selectedIndex == index;
                      return Expanded(
                        child: BtnMini(
                          icon: index == 0
                              ? widget.textIcons
                              : null,
                          number: widget.numbers?[index],
                          text: widget.texts![index],
                          textStyle: AppTextStyle.text14bold.copyWith(
                            color: isSelected
                                ? Colors.white
                                : Colors.white54,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 10,
                          ),
                          color: Colors.transparent,
                          onPressed: () => _onItemTap(index),
                        ),
                      );
                    },
                  ),
                ),
              Positioned(
                left: itemWidth * page,
                bottom: 0,
                child: Container(
                  width: itemWidth,
                  height: 0.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              children: widget.pages,
            ),
          ),
        ],
      ),
    );
  }
}