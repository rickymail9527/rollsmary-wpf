using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class AccTypeUpDnLst : RollsMary.Base.Helpers.OptionLstBase {
        public AccTypeUpDnLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.All });
                Options.Add(new Option() { Key = "U", Title = Lang.AccTypeUp });
                Options.Add(new Option() { Key = "E", Title = Lang.AccTypeExtend });
                Options.Add(new Option() { Key = "D", Title = Lang.AccTypeDn });
                Options.Add(new Option() { Key = "-", Title = Lang.txtChangeLevel });
            }
        }
    }
}
