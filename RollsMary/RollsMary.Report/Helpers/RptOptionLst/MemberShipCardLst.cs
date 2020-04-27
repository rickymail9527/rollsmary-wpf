using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Report.Helpers.RptOptionLst {
    class MemberShipCardLst : OptionLstBase {
        private static List<Option> __lst = new List<Option>();
        public MemberShipCardLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll }); //全部
                if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                    __lst = Func.Get_ValueSource("AGENT_ACCT_CADE", false);
                }
                Options.AddRange(__lst);
            }
        }
    }
}
