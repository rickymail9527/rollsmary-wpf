using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class StoreNegativeOptLst : OptionLstBase {
        public StoreNegativeOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "Y", Title = Lang.txtStoreNegative });
                Options.Add(new Option() { Key = "N", Title = Lang.txtStoreNonNegative });
            }
        }
    }
}