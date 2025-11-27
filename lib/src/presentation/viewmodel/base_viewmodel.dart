import 'package:flutter/material.dart';
class BaseViewModel extends ChangeNotifier {
  bool _loading = false;
  
  // Este es el Getter que necesita la vista
  bool get isLoading => _loading; 

  void setLoading(bool val) {
    _loading = val;
    notifyListeners();
  }
}