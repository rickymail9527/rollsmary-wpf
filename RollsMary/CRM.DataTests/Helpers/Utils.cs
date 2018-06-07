using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.DataTests.Helpers {
    public static class Utils {
        public static ObservableCollection<Option> GetLookupList(string pType, bool pEmptyOption = true, bool pIsShowCodeTitle = true) {
            ObservableCollection<Option> lookupList = new ObservableCollection<Option>();
            if (pEmptyOption) {
                lookupList.Add(new Option { Title = string.Empty, Key = string.Empty });
            }
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(x => x.wType == pType && x.wStatus == 'A').ToList()) {
                    if (pIsShowCodeTitle)
                        lookupList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wCode });
                    else
                        lookupList.Add(new Option { Title = result.wTitle.Trim(), Key = result.wCode });
                }
            }
            return lookupList;
        }
    }
}
