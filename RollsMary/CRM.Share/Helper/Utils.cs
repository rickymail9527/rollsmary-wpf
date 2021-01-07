using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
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

        public static ObservableCollection<Option> GetLookupList(string pType, bool pEmptyOption = true, string parentCode = "", bool pIsShowCodeTitle = true) {
            ObservableCollection<Option> lookupList = new ObservableCollection<Option>();
            if (pEmptyOption) {
                lookupList.Add(new Option { Title = string.Empty, Key = string.Empty });
            }
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == pType && obj.wParentCode == parentCode).ToList()) {
                    if (pIsShowCodeTitle)
                        lookupList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                    else
                        lookupList.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }
            }
            return lookupList;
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