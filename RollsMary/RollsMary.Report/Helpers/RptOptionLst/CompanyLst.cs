using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CompanyLst : OptionLstBase {
        public CompanyLst() {
            if (Options == null) {
                Options = new List<Option>();
                foreach (UcCompanyModel item in SysInfo.UcCompany) {
                    Options.Add(new Option() { Key = item.wCompNo.ToString(), Title = item.wCName });
                }
            }
        }
    }
}
