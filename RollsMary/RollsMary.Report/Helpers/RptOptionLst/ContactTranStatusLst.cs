using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class ContactTranStatusLst : OptionLstBase {
        public ContactTranStatusLst() {
            if (Options == null) {
                Options = new List<Option>();
                if (SysInfo.mCRMDBLookup?.Count > 0) {
                    foreach (var item in SysInfo.mCRMDBLookup.Where(item => item.wType == "CONTACT_TRAN_STATUS").OrderBy(item => item.wSeqNo)) {
                        Options.Add(new Option { Title = item.wTitle, Key = item.wCode });
                    }
                }
            }
        }
    }
}
