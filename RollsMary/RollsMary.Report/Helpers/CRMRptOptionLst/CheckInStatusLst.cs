using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class CheckInStatusLst : OptionLstBase {
        public CheckInStatusLst() {
            if (Options == null)
                Options = new List<Option> {
                    new Option { Key = string.Empty, Title = string.Empty },
                    new Option { Key = "P", Title = Lang.wInProgress },
                    new Option { Key = "C", Title = Lang.wCompleted }
                };
        }
    }
}
