import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/cubit/bottom_nav_cubit/bottom_nav_cubit.dart';
import 'package:tvk_poster/presentation/cubit/home_cubit/chips_cubit.dart';
import 'package:tvk_poster/presentation/views/create/create_screen.dart';
import 'package:tvk_poster/presentation/views/home/home_screen.dart';
import 'package:tvk_poster/presentation/views/myPost/my_post_screen.dart';

class BtmNavBar extends StatelessWidget {
  const BtmNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final PageController pageController = PageController();

    return BlocBuilder<BottomNavCubit, int>(
      builder: (context, selectedIndex) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: PageView(
              controller: pageController,
              physics: const NeverScrollableScrollPhysics(), // disable swipe
              onPageChanged: (index) =>
                  context.read<BottomNavCubit>().changeTab(index),
              children: const [HomeScreen(), CreateScreen(), MyPostScreen()],
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: (index) {
              context.read<BottomNavCubit>().changeTab(index);
              context.read<ChipsCubit>().clear();
              pageController.jumpToPage(index);
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: AppColorConstants.primaryColor,
            unselectedItemColor: Colors.black,
            items: [
              _navItem(
                'assets/icons/home.svg',
                AppLocalizations.of(context).home,
                selectedIndex == 0,
              ),
              _navItem(
                'assets/icons/create.svg',
                AppLocalizations.of(context).create,
                selectedIndex == 1,
              ),
              _navItem(
                'assets/icons/trends.svg',
                AppLocalizations.of(context).myPost,
                selectedIndex == 2,
              ),
            ],
          ),
        );
      },
    );
  }

  BottomNavigationBarItem _navItem(String path, String label, bool isSelected) {
    return BottomNavigationBarItem(
      icon: SvgPicture.asset(
        path,
        color: isSelected ? AppColorConstants.primaryColor : Colors.black,
        height: 25,
        width: 25,
      ),
      label: label,
    );
  }
}
