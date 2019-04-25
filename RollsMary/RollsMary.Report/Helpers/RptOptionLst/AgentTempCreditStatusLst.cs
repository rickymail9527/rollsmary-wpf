using RollsMary.Base.Model;
using RollsMary.Base.Helpers;
using RollsMary.Report.Helpers.RptOptionLst;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class AgentTempCreditStatusLst : OptionLstBase {
        public AgentTempCreditStatusLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.All });
                Options.Add(new Option() { Key = "P", Title = Lang.txtPending });
                Options.Add(new Option() { Key = "A", Title = Lang.statusActive });
                Options.Add(new Option() { Key = "C", Title = Lang.txtCancel });
                Options.Add(new Option() { Key = "D", Title = Lang.txtFinished });

            }
        }
    }
}