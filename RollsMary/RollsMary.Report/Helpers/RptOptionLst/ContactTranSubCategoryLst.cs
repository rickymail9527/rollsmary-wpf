using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class ContactTranSubCategoryLst : OptionLstBase {
        public ContactTranSubCategoryLst() {

            if (Options == null) {
                Options = new List<Option>();
                if (SysInfo.mCRMDBLookup?.Count > 0) {
                    var list = SysInfo.mCRMDBLookup.Where(item => item.wType == "CONTACT_SUB_CATEGORY" && item.wStatus == 'A');
                    foreach (var item in list) {
                        Options.Add(new Option { Title = item.wTitle, Key = item.wCode });
                    }
                }
            }
        }
    }
}
