// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/zakat_calculator_controller.dart';
import 'package:nazar_e_alam/helper/route_helper.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/zakat/item_field.dart';
import 'package:nazar_e_alam/view/screens/zakat/result_field.dart';

/// Zakat Calculator, shared by the classic and modern layouts.
class ModernZakatCalculatorScreen extends StatefulWidget {
  final bool appBackButton;
  const ModernZakatCalculatorScreen({super.key, required this.appBackButton});

  @override
  State<ModernZakatCalculatorScreen> createState() =>
      _ModernZakatCalculatorScreenState();
}

class _ModernZakatCalculatorScreenState
    extends State<ModernZakatCalculatorScreen> {
  // Kept in state so a rebuild never wipes what the user typed.
  final _nisab = TextEditingController();

  @override
  void dispose() {
    _nisab.dispose();
    super.dispose();
  }

  void _calculate(ZakatCalculatorController c) {
    if (!(c.zakatCalculatorformkey.currentState?.validate() ?? false)) return;
    c.zakatCalculatorformkey.currentState!.save();
    FocusScope.of(context).unfocus();
    c.getTotalOwn();
    c.getTotalOwe();
    c.getEqual();
    c.getZakat();
  }

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: 'zakat_calculator'.tr,
      back: widget.appBackButton,
      actions: [
        IconButton(
          onPressed: () => Get.toNamed(RouteHelper.zakatDetaile),
          icon: SvgPicture.asset(
            Images.Icon_Details,
            color: Colors.white,
            height: 28,
          ),
        ),
      ],
      body: GetBuilder<ZakatCalculatorController>(
        init: ZakatCalculatorController(),
        builder: (c) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: ModernStyle.page(context),
          child: Form(
            key: c.zakatCalculatorformkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _ZakatHeading('what_i_own'),
            _ZakatSection(
              icon: Icons.payments_outlined,
              title: 'my_cash'.tr, description: 'enter_the_amount_of_cash_you_have'.tr,
              children: [
              ItemField(fieldName: 'cash_in_bank_accounts'.tr, controllerValue: c.own_bank_cash),
              ItemField(fieldName: 'cash_in_hand'.tr, controllerValue: c.own_cash),
              ],
            ),
            _ZakatSection(
              icon: Icons.handshake_outlined,
              title: 'money_owed_to_me'.tr, description: 'if_you_have_lent_money_to_someone_and_are_confident_it_will_be_repaid'.tr,
              children: [
              ItemField(fieldName: 'loan'.tr, controllerValue: c.own_loan),
              ItemField(fieldName: 'money_expected_from_a_sale'.tr, controllerValue: c.own_money_expected),
              ],
            ),
            _ZakatSection(
              icon: Icons.diamond_outlined,
              title: 'my_gold_and_silver'.tr, description: 'if_you_are_not_sure_how_much_your_gold_and_silver'.tr,
              children: [
              ItemField(fieldName: 'gold'.tr, controllerValue: c.own_gold),
              ItemField(fieldName: 'silver'.tr, controllerValue: c.own_silver),
              ],
            ),
            _ZakatSection(
              icon: Icons.trending_up_rounded,
              title: 'my_shares'.tr, description: 'if_you_own_stocks_and_shares_zakat_is_due_on_them'.tr,
              children: [
              ItemField(fieldName: 'sharesbought_exclusively_to_resell_for_capital_gain'.tr, controllerValue: c.own_shares_bought_exclusively),
              ItemField(fieldName: 'shares_bought_for_any_other_reason'.tr, controllerValue: c.own_shares_bought),
              ],
            ),
            _ZakatSection(
              icon: Icons.elderly_rounded,
              title: 'my_pensions'.tr, description: 'if_you_have_a_defined_contribution_pension_scheme'.tr,
              children: [
              ItemField(fieldName: 'amount_of_pension'.tr, controllerValue: c.own_pension),
              ],
            ),
            _ZakatSection(
              icon: Icons.savings_outlined,
              title: 'my_ISAs_junior_ISAs_and_child_trust_funds'.tr, description: 'zakat_is_payable_on_ISAs_and_Child_Trust_Funds'.tr,
              children: [
              ItemField(fieldName: 'stocks_and_shares_ISA_CTF'.tr, controllerValue: c.own_stocks),
              ItemField(fieldName: 'cash_ISA'.tr, controllerValue: c.own_cash_isa),
              ],
            ),
            _ZakatSection(
              icon: Icons.currency_bitcoin_rounded,
              title: 'my_crypto'.tr, description: 'enter_the_value_of_any_cryptocurrencies_you_own_in_pounds'.tr,
              children: [
              ItemField(fieldName: 'cryptocurrency_value'.tr, controllerValue: c.own_cryptocurrency),
              ],
            ),
            _ZakatSection(
              icon: Icons.storefront_outlined,
              title: 'my_business_assets'.tr, description: 'business_assets_include_cash'.tr,
              children: [
              ItemField(fieldName: 'business_cash'.tr, controllerValue: c.own_business_cash),
              ItemField(fieldName: 'business_receivables'.tr, controllerValue: c.own_business_receivables),
              ItemField(fieldName: 'business_stock'.tr, controllerValue: c.own_business_stock),
              ],
            ),
                const _ZakatHeading('money_i_owe'),
            _ZakatSection(
              icon: Icons.receipt_long_outlined,
              description: 'for_long_term_debts'.tr,
              children: [
              ItemField(fieldName: 'mortgage'.tr, controllerValue: c.owe_mortgage),
              ItemField(fieldName: 'utility_bills'.tr, controllerValue: c.owe_utility_bills),
              ItemField(fieldName: 'personal_loans'.tr, controllerValue: c.owe_personal_loans),
              ItemField(fieldName: 'overdraft'.tr, controllerValue: c.owe_overdraft),
              ItemField(fieldName: 'credit_card'.tr, controllerValue: c.owe_credit_card),
              ItemField(fieldName: 'business_liabilities'.tr, controllerValue: c.owe_business_libilities),
              ],
            ),
                const _ZakatHeading('all_done'),
                ModernCard(
                  highlighted: true,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ResultField(
                              readOnly: true,
                              labelText: 'what_i_have'.tr,
                              controllerValue: c.totalOwn,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ResultField(
                              readOnly: true,
                              labelText: 'what_i_owe'.tr,
                              controllerValue: c.totalOwe,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ResultField(
                        readOnly: true,
                        labelText: 'is_equal_to'.tr,
                        controllerValue: c.equal,
                      ),
                      const SizedBox(height: 12),
                      ResultField(
                        readOnly: false,
                        labelText: 'todays_nisab'.tr,
                        controllerValue: _nisab,
                        onSaved: (value) => c.nisab = value ?? '',
                        validator: (value) =>
                            c.validateTotalNisab(value ?? ''),
                      ),
                      const SizedBox(height: 12),
                      ResultField(
                        readOnly: true,
                        large: true,
                        labelText: 'my_zakat_is'.tr,
                        controllerValue: c.totalZakat,
                      ),
                      const SizedBox(height: 16),
                      ModernPrimaryButton(
                        text: 'click_for_result'.tr,
                        icon: Icons.calculate_outlined,
                        onPressed: () => _calculate(c),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ZakatHeading extends StatelessWidget {
  final String labelKey;
  const _ZakatHeading(this.labelKey);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Text(labelKey.tr, style: AppType.title(AppPalette.of(context))),
    );
  }
}

class _ZakatSection extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String description;
  final List<Widget> children;

  const _ZakatSection({
    required this.icon,
    this.title,
    required this.description,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ModernIconBadge(icon: icon, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title ?? description,
                  style: title == null
                      ? AppType.muted(AppPalette.of(context))
                      : AppType.title(AppPalette.of(context)),
                ),
              ),
            ],
          ),
          if (title != null) ...[
            const SizedBox(height: 10),
            Text(description, style: AppType.muted(AppPalette.of(context))),
          ],
          for (final child in children) ...[
            const SizedBox(height: 12),
            child,
          ],
        ],
      ),
    );
  }
}
