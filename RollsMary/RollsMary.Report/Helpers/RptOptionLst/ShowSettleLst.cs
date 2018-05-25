using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ShowSettleLst : OptionLstBase {
        public ShowSettleLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = ConstantString.CHECKBOXVALUE_N, Title = Lang.txtMRemainderRecord });
                Options.Add(new Option() { Key = ConstantString.CHECKBOXVALUE_Y, Title = Lang.txtMReturnRecord });
                Options.Add(new Option() { Key = "P", Title = Lang.txtPreMOfTM });
                //-- 功能與報表分開.. 2015-04-13
                //Options.Add(new Option() { Key = "N", Title = Lang.txtPreMOfTM });
            }
        }
    }
}