using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CageLst : OptionLstBase {
        public CageLst() {
            if (Options == null) {
                Options = new List<Option>();
                foreach (UcCompanyModel item in SysInfo.UcCompany) {
                    Options.Add(new Option() { Key = item.wCageCodeIn == null ? string.Empty : item.wCageCodeIn, Title = item.wCageCName == null ? string.Empty : item.wCageCName });
                    //Options.Add(new Option() { Key = item.wCompNo.ToString(), Title = item.wCName == null ? string.Empty : item.wCName });
                }
            }
        }
    }
}
