using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class GiftCategoryCodeLst : OptionLstBase {
        public GiftCategoryCodeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "GIFT", Title = Lang.GiftCategory_GIFT });
                Options.Add(new Option() { Key = "SERVICE", Title = Lang.GiftCategory_SERVICE });
            }
        }
    }
}
