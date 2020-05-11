using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class OperateCompOptLst : OptionLstBase {
       public OperateCompOptLst() {
        if (Options == null) {
                Options = new List<Option>();
                if (LoginInfo.wIsOperateNewDbFlow) {
                    if (SysInfo.ReportOperateCompOptLst.Count > 0 && Options.Count == 0) {
                        SysInfo.ReportOperateCompOptLst.Where(s => s.Type == "OPERATECOMP").ToList().ForEach(s => Options.Add(new Option() { Key = s.Key, Title = s.Title }));
                    }
                } else {
                    if (SysInfo.mLookup.Count > 0 && Options.Count == 0) {
                        Options = Func.Get_ValueSource("OPERATECOMP", false);
                    }
                }
                Options.Insert(0, new Option() { Key = string.Empty, Title = Lang.CompanyGroup });
            }
       }
    }
}
