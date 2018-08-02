using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class DepCondSearchTypeLst : OptionLstBase {
        public DepCondSearchTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = DepCondSearchType.I.ToString(), Title = Lang.global_txtChipTranTypeI });
                Options.Add(new Option() { Key = DepCondSearchType.B.ToString(), Title = Lang.txtChipTranTypeB });
                Options.Add(new Option() { Key = DepCondSearchType.M.ToString(), Title = Lang.txtMSOrder });
                Options.Add(new Option() { Key = DepCondSearchType.F.ToString(), Title = Lang.txtFMSCard });
                //Options.Add(new Option() { Key = DepCondSearchType.FI.ToString(), Title = Lang.txtFMSCard_I });
                //Options.Add(new Option() { Key = DepCondSearchType.FY.ToString(), Title = Lang.txtFMSCard_Y });
                //Options.Add(new Option() { Key = DepCondSearchType.FF.ToString(), Title = Lang.txtFMSCard_F });
                Options.Add(new Option() { Key = DepCondSearchType.S.ToString(), Title = Lang.txtHSCard });
                Options.Add(new Option() { Key = DepCondSearchType.C.ToString(), Title = Lang.txtCHSCard });
                Options.Add(new Option() { Key = DepCondSearchType.H.ToString(), Title = Lang.txtFDeSlip });
                Options.Add(new Option() { Key = DepCondSearchType.O.ToString(), Title = Lang.txtOpCard });
                Options.Add(new Option() { Key = DepCondSearchType.TB.ToString(), Title = Lang.txtCustChipTranTypeTB });
                Options.Add(new Option() { Key = DepCondSearchType.G.ToString(), Title = Lang.txtGMCard });
            }
        }
    }
}