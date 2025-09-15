import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // النصوص العامة
  String get appName => locale.languageCode == 'ar' ? 'متجر الورد' : 'Flower Store';
  String get welcome => locale.languageCode == 'ar' ? 'مرحباً' : 'Welcome';
  String get login => locale.languageCode == 'ar' ? 'تسجيل الدخول' : 'Login';
  String get register => locale.languageCode == 'ar' ? 'إنشاء حساب' : 'Register';
  String get email => locale.languageCode == 'ar' ? 'البريد الإلكتروني' : 'Email';
  String get password => locale.languageCode == 'ar' ? 'كلمة المرور' : 'Password';
  String get confirmPassword => locale.languageCode == 'ar' ? 'تأكيد كلمة المرور' : 'Confirm Password';
  String get name => locale.languageCode == 'ar' ? 'الاسم' : 'Name';
  String get phone => locale.languageCode == 'ar' ? 'رقم الهاتف' : 'Phone';
  String get address => locale.languageCode == 'ar' ? 'العنوان' : 'Address';
  
  // أنواع المستخدمين
  String get customer => locale.languageCode == 'ar' ? 'زبون' : 'Customer';
  String get seller => locale.languageCode == 'ar' ? 'تاجر' : 'Seller';
  String get selectUserType => locale.languageCode == 'ar' ? 'اختر نوع الحساب' : 'Select Account Type';
  
  // الصفحات الرئيسية
  String get home => locale.languageCode == 'ar' ? 'الرئيسية' : 'Home';
  String get products => locale.languageCode == 'ar' ? 'المنتجات' : 'Products';
  String get cart => locale.languageCode == 'ar' ? 'السلة' : 'Cart';
  String get orders => locale.languageCode == 'ar' ? 'الطلبات' : 'Orders';
  String get profile => locale.languageCode == 'ar' ? 'الملف الشخصي' : 'Profile';
  
  // المنتجات
  String get addProduct => locale.languageCode == 'ar' ? 'إضافة منتج' : 'Add Product';
  String get productName => locale.languageCode == 'ar' ? 'اسم المنتج' : 'Product Name';
  String get description => locale.languageCode == 'ar' ? 'الوصف' : 'Description';
  String get price => locale.languageCode == 'ar' ? 'السعر' : 'Price';
  String get quantity => locale.languageCode == 'ar' ? 'الكمية' : 'Quantity';
  String get addToCart => locale.languageCode == 'ar' ? 'إضافة للسلة' : 'Add to Cart';
  String get search => locale.languageCode == 'ar' ? 'البحث' : 'Search';
  
  // السلة والطلبات
  String get checkout => locale.languageCode == 'ar' ? 'إتمام الطلب' : 'Checkout';
  String get total => locale.languageCode == 'ar' ? 'المجموع' : 'Total';
  String get orderStatus => locale.languageCode == 'ar' ? 'حالة الطلب' : 'Order Status';
  String get pending => locale.languageCode == 'ar' ? 'قيد الانتظار' : 'Pending';
  String get preparing => locale.languageCode == 'ar' ? 'قيد التحضير' : 'Preparing';
  String get delivering => locale.languageCode == 'ar' ? 'قيد التوصيل' : 'Delivering';
  String get completed => locale.languageCode == 'ar' ? 'مكتمل' : 'Completed';
  
  // الدفع
  String get payment => locale.languageCode == 'ar' ? 'الدفع' : 'Payment';
  String get cashOnDelivery => locale.languageCode == 'ar' ? 'الدفع عند الاستلام' : 'Cash on Delivery';
  String get creditCard => locale.languageCode == 'ar' ? 'بطاقة ائتمان' : 'Credit Card';
  
  // الرسائل
  String get success => locale.languageCode == 'ar' ? 'نجح' : 'Success';
  String get error => locale.languageCode == 'ar' ? 'خطأ' : 'Error';
  String get loading => locale.languageCode == 'ar' ? 'جاري التحميل...' : 'Loading...';
  String get noProducts => locale.languageCode == 'ar' ? 'لا توجد منتجات' : 'No Products';
  String get emptyCart => locale.languageCode == 'ar' ? 'السلة فارغة' : 'Cart is Empty';
  
  // أخرى
  String get logout => locale.languageCode == 'ar' ? 'تسجيل الخروج' : 'Logout';
  String get save => locale.languageCode == 'ar' ? 'حفظ' : 'Save';
  String get cancel => locale.languageCode == 'ar' ? 'إلغاء' : 'Cancel';
  String get delete => locale.languageCode == 'ar' ? 'حذف' : 'Delete';
  String get edit => locale.languageCode == 'ar' ? 'تعديل' : 'Edit';
  String get selectImage => locale.languageCode == 'ar' ? 'اختر صورة' : 'Select Image';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ar', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}