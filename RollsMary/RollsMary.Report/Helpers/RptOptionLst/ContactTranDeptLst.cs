using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class ContactTranDeptLst : OptionLstBase {
        public ContactTranDeptLst() {
            if (Options == null) {
                Options = SysInfo.Department?.Where(item => (item.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && item.wIsRealDept == 'Y').OrderBy(item => item.wSeqNo).Select(item => new Option { Title = (string.IsNullOrWhiteSpace(item.wDeptCode_CRM) ? string.Empty : item.wDeptCode_CRM + " - ") + item.wCName, Key = item.wCode, KeyID = item.RowID }).ToList();
            }
        }
    }
}
