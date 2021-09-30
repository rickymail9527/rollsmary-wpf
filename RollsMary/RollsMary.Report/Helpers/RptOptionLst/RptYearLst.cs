using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers.RptOptionLst  {
    public class RptYearLst : RollsMary.Base.Helpers.OptionLstBase {
        public RptYearLst() {
            if (Options == null) {
                Options = new List<Option>();
                foreach (Option _item in YearLst.Options) {
                    Options.Add(_item);
                }
            }
        }
    }
}
