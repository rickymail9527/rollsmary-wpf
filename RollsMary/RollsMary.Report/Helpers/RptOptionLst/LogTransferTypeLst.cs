using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class LogTransferTypeLst : RollsMary.Base.Helpers.OptionLstBase {
        public LogTransferTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.All });
                Options.Add(new Option() { Key = "FINANCIAL_CENTRE", Title = Lang.txtTransferCentre });
                Options.Add(new Option() { Key = "MARKERDTLV2", Title = Lang.typeMarkerDtlV2_Core });
                Options.Add(new Option() { Key = "PIT", Title = Lang.typePLACE_ROOT_Core });
                Options.Add(new Option() { Key = "AGENT_INSERT", Title = Lang.global_txtAgentTypeNew });
            }
        }
    }
}
