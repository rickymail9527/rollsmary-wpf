using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class ServiceCounterLst : OptionLstBase {
        public ServiceCounterLst() {
            if (Options == null) {
                Options = SysInfo.mServiceCounter?.Select(result => new Option { Title = result.wCode.Trim() + " - " + result.wName.Trim(), Key = result.RowID.ToString() }).ToList();
            }
        }

        public string SelectOptionKey() {
            return LoginInfo.wServiceCounterRid.ToString();
        }
    }
}
