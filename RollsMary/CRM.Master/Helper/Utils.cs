using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.Helper {
    public static class Utils {

        public static ObservableCollection<Option> GetLookupList(string pType, bool pEmptyOption = true, string parentCode = "", bool pIsShowCodeTitle = true) {
            ObservableCollection<Option> lookupList = new ObservableCollection<Option>();
            if (pEmptyOption) {
                lookupList.Add(new Option { Title = string.Empty, Key = string.Empty });
            }
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == pType && obj.wParentCode == parentCode).ToList()) {
                    //if (!string.IsNullOrWhiteSpace(parentCode) && result.wParentCode.Trim() == parentCode) {
                    //    if (pIsShowCodeTitle)
                    //        lookupList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                    //    else
                    //        lookupList.Add(new Option { Title = result.wTitle, Key = result.wCode });
                    //} else {
                    //    if (pIsShowCodeTitle)
                    //        lookupList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                    //    else
                    //        lookupList.Add(new Option { Title = result.wTitle, Key = result.wCode });
                    //}
                    if (pIsShowCodeTitle)
                        lookupList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
                    else
                        lookupList.Add(new Option { Title = result.wTitle, Key = result.wCode });
                }
            }
            return lookupList;
        }

    }
}
