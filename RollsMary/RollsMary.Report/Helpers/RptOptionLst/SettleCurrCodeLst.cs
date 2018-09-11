using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers.RptOptionLst {
   public class SettleCurrCodeLst : OptionLstBase {
        public SettleCurrCodeLst() {
            if (Options == null) {
                Options = new List<Option>();
                if (Share.Global.SysInfo.ReportAccountingOptLst.Count > 0 && Options.Count == 0) {
                    Share.Global.SysInfo.ReportAccountingOptLst.Where(s => 
                                        s.Type == ReportAccountingOptLstType.SettleCurrCodeOptLst).ToList().ForEach(s => 
                                        Options.Add(new Option() { Key = s.Key, Title = s.Title }));
                }
            }
        }
    }
}
