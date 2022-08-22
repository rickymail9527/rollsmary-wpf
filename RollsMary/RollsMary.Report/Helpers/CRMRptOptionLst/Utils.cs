using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    static class Utils {
        public static List<Option> GetLookupList(string pType, bool pEmptyOption = true, bool pIsShowCodeTitle = true) {
            var lookupList = new List<Option> {
                new Option { Title = string.Empty, Key = string.Empty }
            };
            if (SysInfo.mCRMDBLookup?.Any() == true) {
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
