using System.Collections.Generic;
using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class AgentTypeLst : OptionLstBase {
        public AgentTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "AGENT", Title = Lang.wAgent });
                Options.Add(new Option() { Key = "GAMBLERS", Title = Lang.txtPlayer });
            }
        }
    }
}
