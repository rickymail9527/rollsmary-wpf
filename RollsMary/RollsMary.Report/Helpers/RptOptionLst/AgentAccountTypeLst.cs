using System.Collections.Generic;
using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class AgentAccountTypeLst : OptionLstBase {
        public AgentAccountTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "N01", Title = Lang.global_txtAgentAccountType_N01 });
                Options.Add(new Option() { Key = "G01", Title = Lang.global_txtAgentAccountType_G01 });
                Options.Add(new Option() { Key = "G02", Title = Lang.global_txtAgentAccountType_G02 });
                Options.Add(new Option() { Key = "G03", Title = Lang.global_txtAgentAccountType_G03 });
                Options.Add(new Option() { Key = "G04", Title = Lang.global_txtAgentAccountType_G04 });
                Options.Add(new Option() { Key = "G05", Title = Lang.global_txtAgentAccountType_G05 });
                Options.Add(new Option() { Key = "G06", Title = Lang.global_txtAgentAccountType_G06 });
                Options.Add(new Option() { Key = "A01", Title = Lang.global_txtAgentAccountType_A01 });
                Options.Add(new Option() { Key = "A02", Title = Lang.global_txtAgentAccountType_A02 });
                Options.Add(new Option() { Key = "A03", Title = Lang.global_txtAgentAccountType_A03 });
                Options.Add(new Option() { Key = "A04", Title = Lang.global_txtAgentAccountType_A04 });
                Options.Add(new Option() { Key = "S01", Title = Lang.global_txtAgentAccountType_S01 });
                Options.Add(new Option() { Key = "S02", Title = Lang.global_txtAgentAccountType_S02 });
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
            }
        }
    }
}
