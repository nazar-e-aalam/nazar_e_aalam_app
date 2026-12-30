// ignore_for_file: deprecated_member_use
// ignore_for_file: non_constant_identifier_names, prefer_null_aware_operators, strict_top_level_inference

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ZakatCalculatorController extends GetxController {
  final zakatCalculatorformkey = GlobalKey<FormState>();

  //------------- Global Variable forSection   ------------//
  double oweResult = 0;
  double ownResult = 0;
  double equalResult = 0;
  double total_zakat = 0;

  //------------- All result TextEditingController Section   ------------//
  final totalOwn = TextEditingController();
  final totalOwe = TextEditingController();
  final equal = TextEditingController();
  // final isApiNisabExist = TextEditingController(
  //     text: Get.find<SettingsController>()
  //                 .mosqueSettingsApiData!
  //                 .data!
  //                 .automaticPayerTime ==
  //             true
  //         ? null
  //         : Get.find<SettingsController>()
  //                     .mosqueSettingsApiData!
  //                     .data!
  //                     .zakatNisab ==
  //                 null
  //             ? null
  //             : "${Get.find<SettingsController>().mosqueSettingsApiData!.data!.currencySymbol} ${Get.find<SettingsController>().mosqueSettingsApiData!.data!.zakatNisab}");
  // final totalNisab = TextEditingController(
  //     text: Get.find<SettingsController>()
  //                 .mosqueSettingsApiData!
  //                 .data!
  //                 .automaticPayerTime ==
  //             true
  //         ? null
  //         : Get.find<SettingsController>()
  //                     .mosqueSettingsApiData!
  //                     .data!
  //                     .zakatNisab ==
  //                 null
  //             ? null
  //             : Get.find<SettingsController>()
  //                 .mosqueSettingsApiData!
  //                 .data!
  //                 .zakatNisab
  //                 .toString());
  final totalZakat = TextEditingController();
  String nisab = "";
  String? validateTotalNisab(String value) {
    if (value.isEmpty) {
      return 'enter_your_Current_Nisab'.tr;
    }
    return null;
  }

  //------------- Variable for Own section ------------//

  final own_bank_cash = TextEditingController();
  final own_cash = TextEditingController();
  final own_loan = TextEditingController();
  final own_money_expected = TextEditingController();
  final own_gold = TextEditingController();
  final own_silver = TextEditingController();
  final own_shares_bought_exclusively = TextEditingController();
  final own_shares_bought = TextEditingController();
  final own_pension = TextEditingController();
  final own_stocks = TextEditingController();
  final own_cash_isa = TextEditingController();
  final own_cryptocurrency = TextEditingController();
  final own_business_cash = TextEditingController();
  final own_business_receivables = TextEditingController();
  final own_business_stock = TextEditingController();

  //------------- Variable for Owe section ------------//
  final owe_mortgage = TextEditingController();
  final owe_utility_bills = TextEditingController();
  final owe_personal_loans = TextEditingController();
  final owe_overdraft = TextEditingController();
  final owe_credit_card = TextEditingController();
  final owe_business_libilities = TextEditingController();

  getTotalOwn() {
    double ownSum =
        _amount(own_bank_cash) +
        _amount(own_cash) +
        _amount(own_loan) +
        _amount(own_money_expected) +
        _amount(own_gold) +
        _amount(own_silver) +
        _amount(own_shares_bought_exclusively) +
        _amount(own_shares_bought) +
        _amount(own_pension) +
        _amount(own_stocks) +
        _amount(own_cash_isa) +
        _amount(own_cryptocurrency) +
        _amount(own_business_cash) +
        _amount(own_business_receivables) +
        _amount(own_business_stock);
    ownResult = ownSum;
    totalOwn.text = ownResult.toString();
  }

  getTotalOwe() {
    double ownSum =
        _amount(owe_mortgage) +
        _amount(owe_utility_bills) +
        _amount(owe_personal_loans) +
        _amount(owe_overdraft) +
        _amount(owe_credit_card) +
        _amount(owe_business_libilities);
    oweResult = ownSum;
    totalOwe.text = oweResult.toString();
  }

  getEqual() {
    equalResult = ownResult - oweResult;

    equal.text = equalResult.toString();
  }

  getZakat() {
    final limit = _parse(nisab);
    if (equalResult > 0 && equalResult >= limit) {
      total_zakat = (equalResult * 2.5) / 100;
      totalZakat.text = total_zakat.toStringAsFixed(2);
    } else {
      total_zakat = 0;
      totalZakat.text = "zakat_is_not_obligatory_on_you".tr;
    }
  }

  double _parse(String text) =>
      double.tryParse(text.replaceAll(',', '').trim()) ?? 0;

  double _amount(TextEditingController field) => _parse(field.text);
}
