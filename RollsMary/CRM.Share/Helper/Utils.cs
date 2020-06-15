using System;
using System.Threading;
using System.Windows;

namespace CRM.Share.Helper {
    public static class Utils {
        public static void SetTelCountryCode(ref string strTelNumber) {
            if (!string.IsNullOrEmpty(strTelNumber)) {
                strTelNumber = strTelNumber.Trim();
                strTelNumber = string.Format("{0}{1}", "+853", strTelNumber);
                if (!(strTelNumber.IndexOf("+", 0) >= 0)) {
                    strTelNumber = "+" + strTelNumber;
                }
                if ((strTelNumber.Length > 3) && !(strTelNumber.IndexOf("-", 0) >= 0)) {
                    strTelNumber = strTelNumber.Substring(0, 4) + "-" + strTelNumber.Substring(4);
                }
            }
        }

        public static void Invoke(Action action) {
            if (Application.Current.Dispatcher.Thread != Thread.CurrentThread) {
                Application.Current.Dispatcher.Invoke(action);
            } else {
                action.Invoke();
            }
        }
    }
}