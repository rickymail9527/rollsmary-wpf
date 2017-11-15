using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class RemoteOperationTypeLst : OptionLstBase {
        public RemoteOperationTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = RemoteOpType.ROLL.ToString(), Title = Lang.txtRoll });
                Options.Add(new Option() { Key = RemoteOpType.ROLL_C.ToString(), Title = Lang.txtAddCapital });
                Options.Add(new Option() { Key = RemoteOpType.STORE_M.ToString(), Title = Lang.txtStore_Marker });
                Options.Add(new Option() { Key = RemoteOpType.CHIP_B.ToString(), Title = Lang.txtChipTranTypeB });
            }
        }
    }
}