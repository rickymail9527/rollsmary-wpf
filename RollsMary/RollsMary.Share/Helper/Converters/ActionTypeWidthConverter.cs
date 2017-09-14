using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class ActionTypeWidthConverter : IValueConverter {

        //   if (value == null
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            double _keyWidth = 45;
            double _stepMoreWidth = 10;
            double _step = 0;
            double _keyStep = 2;
            if (value == null) return _keyWidth;
            try {
                //5個文字
                string _wide5Str = " ,BOOKMARK,BYPASS,CREDITSTATUS,FIRST_SET_PWD,LASTESTWINLOSS,LOADDATA,NEW,UPDATEPRINT,";
                string _wide4Str = " ,COMPALLSTATUS,CREDITCONTROL,CUSTOMER,PREVIEW,REFRESH,REPORTGRP,RESET_PWD,ROLLINGAMT,SAVE,";
                string _wide3Str = " ,MEMBERCARD,";
                string _wide2Str = " ,DELETE,EDIT,EXPORT,IMPORT,INSERT,MENU,PRINT,REPORT,RESET,SEARCH,SMS,UPDATE,UPLOAD,";
                string _keyValue = string.Format(",{0},", value.ToString());
                if (_wide5Str.IndexOf(_keyValue) > 0) {
                    _step = 5;
                }
                else if (_wide4Str.IndexOf(_keyValue) > 0) {
                    _step = 4;
                }
                else if (_wide3Str.IndexOf(_keyValue) > 0) {
                    _step = 4;
                }
                else if (_wide2Str.IndexOf(_keyValue) > 0) {
                    _step = 2;
                }
                else {
                    _step = 3;
                }
                return (_step - _keyStep) * _stepMoreWidth + _keyWidth;
            }
            catch (Exception) {
            }
            return _keyWidth;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new Exception("");
        }
    }
}