using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class GiftStatusLst : OptionLstBase {
        public GiftStatusLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "ISSUED", Title = Lang.ISSUED });
                Options.Add(new Option() { Key = "REDEEMED", Title = Lang.REDEEMED });
                Options.Add(new Option() { Key = "CANCELLED", Title = Lang.CANCELLED });
                Options.Add(new Option() { Key = "CANCEL_REDEEMED", Title = Lang.CANCEL_REDEEMED });
                Options.Add(new Option() { Key = "DELETED", Title = Lang.DELETED });
                Options.Add(new Option() { Key = "EXPIRED", Title = Lang.EXPIRED });
            }
        }
    }
}