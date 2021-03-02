using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class StoreTypeTranOptLst : OptionLstBase {
        public StoreTypeTranOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "ALL", Title = Lang.All });
                Options.Add(new Option() { Key = "C_TO_W", Title = Lang.txtC_TO_W }); //存C轉WINC
                Options.Add(new Option() { Key = "W_TO_C", Title = Lang.txtW_TO_C }); //WINC轉存C

            }
        }
    }
}
