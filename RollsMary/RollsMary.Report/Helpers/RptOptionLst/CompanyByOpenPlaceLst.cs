using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CompanyByOpenPlaceLst : OptionLstBase {
        public CompanyByOpenPlaceLst() {
            if (Options == null) {
                int[] compNos = new int[] { 21, 25, 26, 36, 43, 85 };
                var liscomp = SysInfo.UcCompany.Where(w => compNos.Contains(w.wCompNo)).ToList();
                Options = new List<Option>();
                foreach (var item in liscomp) {
                    Options.Add(new Option() { Key = item.wCompNo.ToString(), Title = item.wCName });
                }
            }
        }
    }
}
