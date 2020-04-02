using System.Collections.Generic;
using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class RptAgentStatusLst : OptionLstBase {
        public RptAgentStatusLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "A", Title = Lang.txtAgentActive });
                Options.Add(new Option() { Key = "I", Title = Lang.txtAgentInactive });
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
            }
        }
    }
}
