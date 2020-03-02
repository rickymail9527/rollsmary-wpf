using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ChipTypeAllLst : OptionLstBase {
        public ChipTypeAllLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "A", Title = Lang.txtANumber });
                Options.Add(new Option() { Key = "B", Title = Lang.txtBNumber });
            }
        }
    }
}