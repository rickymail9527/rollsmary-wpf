using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class AgencyRoomTypeLst : OptionLstBase {
        public AgencyRoomTypeLst() {
            if (Options == null)
                Options = new List<Option> {
                    new Option { Key = string.Empty, Title = string.Empty },
                    new Option { Key = "Y", Title = Lang.txtTrue },
                    new Option { Key = "N", Title = Lang.txtFalse }
                };
        }
    }
}
