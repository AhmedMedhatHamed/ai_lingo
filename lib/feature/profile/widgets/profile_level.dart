import 'package:ai_lingo/core/utils/app_colors.dart';
import 'package:ai_lingo/core/utils/app_styles.dart';
import 'package:ai_lingo/feature/auth/models/user_model.dart';
import 'package:ai_lingo/feature/home/cubit/home_cubit.dart';
import 'package:ai_lingo/feature/home/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileLevel extends StatefulWidget {
  const ProfileLevel({super.key});

  @override
  State<ProfileLevel> createState() => _ProfileLevelState();
}

class _ProfileLevelState extends State<ProfileLevel> {
  UserModel? user;

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().getUser();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeUserSuccessState) {
          user = state.user;
        }
        return user != null
            ? Column(
                children: [
                  Container(
                    width: 145.0,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(30.0),
                      border: BoxBorder.all(color: Colors.black, width: 3.0),
                    ),
                    child: Center(
                      child: Text(
                        '${user?.level} Level',
                        style: AppStyles.almaraiBoldSize32.copyWith(
                          fontSize: 14.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : SizedBox(width: 145.0, height: 30);
      },
    );
  }
}
