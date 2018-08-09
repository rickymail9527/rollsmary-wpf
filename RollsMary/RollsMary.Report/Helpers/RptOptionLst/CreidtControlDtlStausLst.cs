using RollsMary.Base.Model;
using RollsMary.Base.Helpers;
using RollsMary.Report.Helpers.RptOptionLst;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class CreidtControlDtlStausLst : OptionLstBase {
        public CreidtControlDtlStausLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.All });
                Options.Add(new Option() { Key = "ReceiveCall", Title = Lang.tReceiveCall });
                Options.Add(new Option() { Key = "OtherPplReceiveCall", Title = Lang.tOtherPplReceiveCall });
                Options.Add(new Option() { Key = "TEXTREPLAY", Title = Lang.txtTEXTREPLAY });
                Options.Add(new Option() { Key = "NoReceiveCall", Title = Lang.tNoReceiveCall });
                Options.Add(new Option() { Key = "CannotConnect", Title = Lang.tCannotConnect });
                Options.Add(new Option() { Key = "ShutDown", Title = Lang.tShutDown });
                Options.Add(new Option() { Key = "EmptyNo", Title = Lang.tEmptyNo });
                Options.Add(new Option() { Key = "VoiceMessage", Title = Lang.txtVoiceMessage });
            }                            
        }
    }
}