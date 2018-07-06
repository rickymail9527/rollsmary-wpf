using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Linq;

namespace CRM.Report.Helpers.RptOptionLst {
    public class ServiceCounterLst : OptionLstBase {
        public ServiceCounterLst() {
            if (Options == null) {
                Options = SysInfo.mServiceCounter?.Select(result => new Option { Title = result.wCode.Trim() + " - " + result.wName.Trim(), Key = result.RowID.ToString() }).ToList();
            }
        }
    }
}
