import 'package:ai_lingo/core/utils/app_colors.dart';
import 'package:ai_lingo/core/utils/app_styles.dart';
import 'package:ai_lingo/feature/auth/models/user_model.dart';
import 'package:ai_lingo/feature/home/cubit/home_cubit.dart';
import 'package:ai_lingo/feature/home/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileDetails extends StatefulWidget {
  const ProfileDetails({super.key});

  @override
  State<ProfileDetails> createState() => _ProfileDetailsState();
}

class _ProfileDetailsState extends State<ProfileDetails> {
  UserModel? user;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomeCubit>();
    cubit.checkStreak();
    cubit.getUser();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) => current is HomeUserSuccessState,
      builder: (context, state) {
        if (state is HomeUserSuccessState) {
          user = state.user;
        }

        return Column(
          children: [
            const SizedBox(height: 6.0),
            Row(
              children: [
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    'View Details',
                    style: AppStyles.cairo400Size24.copyWith(
                      fontSize: 16.0,
                      color: AppColors.splashColor,
                    ),
                  ),
                ),
                const SizedBox(width: 2.0),
                const Icon(Icons.arrow_forward_ios, size: 16.0),
              ],
            ),
            const SizedBox(height: 10.0),
            Container(
              height: 95.0,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(color: Colors.black, width: 2.0),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    Text(
                      '${user?.currentStreak ?? 0} Days',
                      style: AppStyles.cairo400Size24.copyWith(
                        fontSize: 16.0,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    const VerticalDivider(color: Colors.white),
                    Text(
                      '${user?.completedConversations ?? 0} (Scenarios\n Completed'
                      ')',
                      style: AppStyles.cairo400Size24.copyWith(
                        fontSize: 16.0,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    const VerticalDivider(color: Colors.white),
                    Text(
                      '${user?.savedWords.length ?? 0} Words',
                      style: AppStyles.cairo400Size24.copyWith(
                        fontSize: 16.0,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
