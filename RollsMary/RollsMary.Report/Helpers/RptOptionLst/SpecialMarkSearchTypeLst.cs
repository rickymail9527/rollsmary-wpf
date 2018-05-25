using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class SpecialMarkSearchTypeLst : OptionLstBase {
        public SpecialMarkSearchTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                //如果用ENUM, KEY會變成空白, 用string頂住先
                //Options.Add(new Option() { Key = SpecialMarkerType.SP_EXPRIED.ToString(), Title = Lang.global_optMarker_M });
                //Options.Add(new Option() { Key = SpecialMarkerType.SP_NOSETTLE.ToString(), Title = Lang.txtDisplayUnSettle });
                Options.Add(new Option() { Key = "SP_EXPRIED", Title = Lang.global_optMarker_M });
                Options.Add(new Option() { Key = "SP_NOSETTLE", Title = Lang.txtDisplayUnSettle });
                }
        }
    }
}
