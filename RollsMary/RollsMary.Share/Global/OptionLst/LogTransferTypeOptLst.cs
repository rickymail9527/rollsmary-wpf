using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class LogTransferTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static LogTransferTypeOptLst() {
            __lst.Add(new Option() { Key = "FINANCIAL_CENTRE", Title = Lang.txtTransferCentre });
            __lst.Add(new Option() { Key = "MARKERDTLV2", Title = Lang.typeMarkerDtlV2_Core });
            __lst.Add(new Option() { Key = "MARKERDTLV2_CH", Title = Lang.typeMarkerDtlV2_Core });
            __lst.Add(new Option() { Key = "MARKERDTLV2_Y", Title = Lang.typeMarkerDtlV2_Core });
            __lst.Add(new Option() { Key = "MARKERDTLV2_F", Title = Lang.typeMarkerDtlV2_Core });
            __lst.Add(new Option() { Key = "PIT", Title = Lang.typePLACE_ROOT_Core });
            __lst.Add(new Option() { Key = "AGENT_INSERT", Title = Lang.global_txtAgentTypeNew });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
