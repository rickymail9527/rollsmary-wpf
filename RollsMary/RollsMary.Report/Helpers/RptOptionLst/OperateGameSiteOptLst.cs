using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Report.Helpers.RptOptionLst {
    public class OperateGameSiteOptLst : OptionLstBase {
        public OperateGameSiteOptLst() {
            if (Options == null) {
                Options = new List<Option>();

                if (SysInfo.mLookup.Count > 0 && Options.Count == 0) {
                    Options = Func.Get_ValueSource("OPERATESITE", true);
                }
            }
        }
    }
}
