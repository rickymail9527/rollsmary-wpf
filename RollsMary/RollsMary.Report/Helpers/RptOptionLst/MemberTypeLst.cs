using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class MemberTypeLst : OptionLstBase {
        public MemberTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "ALL", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "", Title = Lang.txtNotVIP });
                Options.Add(new Option() { Key = "ROYALTY", Title = Lang.txtHMemberCard });
            }
        }
    }
}
