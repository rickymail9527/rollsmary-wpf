using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class AgentIdentityTypeLst : OptionLstBase {
        public AgentIdentityTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "NORMAL", Title = Lang.GiftAgentIdentity_NORMAL });
                Options.Add(new Option() { Key = "HOLD", Title = Lang.GiftAgentIdentity_HOLD });
                Options.Add(new Option() { Key = "FREEZE", Title = Lang.GiftAgentIdentity_FREEZE });
                Options.Add(new Option() { Key = "DE_FREEZE", Title = Lang.GiftAgentIdentity_DEFREEZE });
                Options.Add(new Option() { Key = "%_CANCEL", Title = Lang.GiftAgentIdentity_CANCEL });
            }
        }
    }
}
