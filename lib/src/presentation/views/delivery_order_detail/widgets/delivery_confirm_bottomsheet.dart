import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:spinners_driver/app/constants/status/status.dart';
import 'package:spinners_driver/app/theme/app_colors.dart';
import 'package:spinners_driver/app/theme/app_typography.dart';
import 'package:spinners_driver/src/application/delivery_bloc/delivery_bloc.dart';
import 'package:spinners_driver/src/presentation/constants/app_images.dart';
import 'package:spinners_driver/src/presentation/utils/app_utils.dart';
import 'package:spinners_driver/src/presentation/views/widgets/primary_button_widget.dart';
import 'package:spinners_driver/src/presentation/views/widgets/the_toast_widget.dart';
import 'package:the_responsive_builder/the_responsive_builder.dart';

class DeliveryConfirmBottomsheet extends StatefulWidget {
  const DeliveryConfirmBottomsheet({
    super.key,
    required this.orderId,
    required this.totalCollected,
    required this.totalBillAmount,
    required this.orderRefId,
  });

  final String orderId;
  final double totalCollected;
  final double totalBillAmount;
  final String orderRefId;

  @override
  State<DeliveryConfirmBottomsheet> createState() =>
      _DeliveryConfirmBottomsheetState();
}

class _DeliveryConfirmBottomsheetState
    extends State<DeliveryConfirmBottomsheet> {
  final TextEditingController _bankController = TextEditingController();
  final TextEditingController _cashController = TextEditingController();

  double get _bankAmount => double.tryParse(_bankController.text.trim()) ?? 0.0;
  double get _cashAmount => double.tryParse(_cashController.text.trim()) ?? 0.0;

  @override
  void dispose() {
    _bankController.dispose();
    _cashController.dispose();
    super.dispose();
  }

  void _onConfirmPressed() {
    final bank = _bankAmount;
    final cash = _cashAmount;
    final totalReceived = bank + cash;

    // if (totalReceived - widget.totalCollected > 0.01) {
    //   TheToast.show(
    //     message:
    //         'Total received cannot exceed balance due of AED ${AppUtils.format(widget.totalCollected)}',
    //     context: context,
    //     isError: true,
    //   );
    //   return;
    // }

    final List<Map<String, dynamic>> payments = [
      if (bank > 0) {'method': 'swipeCard', 'amount': bank},
      if (cash > 0) {'method': 'cod', 'amount': cash},
    ];

    context.read<DeliveryBloc>().add(
          DeliveryEvent.confirmDelivery(
            id: widget.orderId,
            payments: payments,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.dp),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          _header(),
          Padding(
            padding: EdgeInsets.fromLTRB(16.dp, 16.dp, 16.dp, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _orderSummary(),
                Gap(18.dp),
                _balanceBillAmountCard(),
                Gap(18.dp),
                _amountInputField(
                  label: 'Amount Received via Bank',
                  iconPath: AppImages.card,
                  controller: _bankController,
                ),
                Gap(8.dp),
                _amountInputField(
                  label: 'Amount Received via Cash',
                  iconPath: AppImages.money,
                  controller: _cashController,
                ),
              ],
            ),
          ),
          Gap(8.dp),
          BlocListener<DeliveryBloc, DeliveryState>(
            listenWhen: (previous, current) =>
                previous.confirmDeliveryStatus != current.confirmDeliveryStatus,
            listener: (context, state) {
              if (state.confirmDeliveryStatus is StatusSuccess) {
                context.router.pop();
                context.read<DeliveryBloc>().add(
                      DeliveryEvent.getOrderDetails(orderId: widget.orderId),
                    );
                TheToast.show(
                  message: 'Delivery confirmed successfully',
                  context: context,
                  isError: false,
                );
              }
              if (state.confirmDeliveryStatus is StatusFailure) {
                TheToast.show(
                  message: state.confirmDeliveryStatus.errorMessage,
                  context: context,
                  isError: true,
                );
              }
            },
            child: BlocBuilder<DeliveryBloc, DeliveryState>(
              builder: (context, state) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.dp),
                  child: PrimaryButtonWidget(
                    height: 48.dp,
                    isLoading: state.confirmDeliveryStatus is StatusLoading,
                    onPressed: _onConfirmPressed,
                    text: 'Mark as Delivered',
                  ),
                );
              },
            ),
          ),
          Gap(8.dp),
          Padding(
            padding: EdgeInsets.only(left: 16.dp, right: 16.dp, bottom: 24.dp),
            child: PrimaryButtonWidget(
              height: 48.dp,
              buttonBgImage: AppImages.buttonGreyBg,
              backgroundColor: AppColors.textGrey,
              onPressed: () {
                context.router.pop();
              },
              text: 'Cancel',
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 12.dp),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.dp),
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.lightGrey,
            width: 1.dp,
          ),
        ),
      ),
      child: Center(
        child: Text(
          'Confirm Delivery Completion',
          style: AppTypography.sfProRoundedSemiBold.copyWith(
            fontSize: 16.sp,
            height: 1.2,
            color: AppColors.textGrey,
          ),
        ),
      ),
    );
  }

  Widget _orderSummary() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _summaryRow(
          label: 'Order ID',
          value: widget.orderRefId,
        ),
        Gap(5.dp),
        _summaryRow(
          label: 'Total Bill Amount',
          value: 'AED ${AppUtils.format(widget.totalBillAmount)}',
        ),
      ],
    );
  }

  Widget _summaryRow({required String label, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.sfProRoundedMedium.copyWith(
            fontSize: 12.sp,
            height: 1.3,
            color: AppColors.textGrey,
          ),
        ),
        Text(
          value,
          style: AppTypography.sfProRoundedMedium.copyWith(
            fontSize: 13.sp,
            height: 1.2,
            color: AppColors.neutral950,
          ),
        ),
      ],
    );
  }

  Widget _balanceBillAmountCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8.dp),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        border: Border.all(
          color: const Color(0xFFE0E7F5),
          width: 1.dp,
        ),
        borderRadius: BorderRadius.circular(8.dp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Balance Bill Amount',
            style: AppTypography.sfProRoundedRegular.copyWith(
              fontSize: 12.sp,
              height: 1.3,
              color: const Color(0xFF19213D),
            ),
          ),
          Text(
            'AED ${AppUtils.format(widget.totalCollected)}',
            style: AppTypography.sfProRoundedSemiBold.copyWith(
              fontSize: 16.sp,
              height: 1.3,
              color: const Color(0xFF8D4200),
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountInputField({
    required String label,
    required String iconPath,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.sfProRoundedMedium.copyWith(
            fontSize: 16.sp,
            height: 1.3,
            color: AppColors.textGrey,
          ),
        ),
        Gap(6.dp),
        Container(
          height: 48.dp,
          padding: EdgeInsets.symmetric(horizontal: 12.dp),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(
              color: AppColors.loginFieldBorderColor,
              width: 1.dp,
            ),
            borderRadius: BorderRadius.circular(12.dp),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                offset: const Offset(1, 1),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              Image.asset(
                iconPath,
                width: 18.dp,
                height: 18.dp,
              ),
              Gap(8.dp),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  style: AppTypography.sfProRoundedSemiBold.copyWith(
                    fontSize: 16.sp,
                    height: 1.2,
                    color: AppColors.neutral950,
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: AppTypography.sfProRoundedSemiBold.copyWith(
                      fontSize: 16.sp,
                      height: 1.2,
                      color: AppColors.countrycodeColor,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              Gap(8.dp),
              Text(
                'AED',
                style: AppTypography.sfProRoundedSemiBold.copyWith(
                  fontSize: 16.sp,
                  height: 1.2,
                  color: AppColors.neutral950,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
