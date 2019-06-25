using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class CompanyLst : OptionLstBase {
        public CompanyLst() {
            if (Options == null) {
                Options = SysInfo.UcCompany?.Where(item => item.wCompNo > 0).GroupBy(item => new { item.wCName, item.wCompNo }).Select(item => new Option { Title = item.Key.wCName, Key = item.Key.wCompNo.ToString() }).ToList();
            }
        }
    }
}
