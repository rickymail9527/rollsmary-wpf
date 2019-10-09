using RollsMary.Base.Model;
using RollsMary.Base.Helpers;
using RollsMary.Report.Helpers.RptOptionLst;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class CCAppointmentStatusLst : OptionLstBase {
        public CCAppointmentStatusLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "NONE", Title = Lang.type_ccAppStatus_NONE });
                Options.Add(new Option() { Key = "SUGGEST", Title = Lang.type_ccAppStatus_SUGGEST });
                Options.Add(new Option() { Key = "INPROGRESS", Title = Lang.type_ccAppStatus_INPROGRESS });
                Options.Add(new Option() { Key = "REJECT", Title = Lang.txtReject });
                Options.Add(new Option() { Key = "FAIL", Title = Lang.type_ccAppStatus_FAIL });
                Options.Add(new Option() { Key = "SUCCESS", Title = Lang.type_ccAppStatus_SUCCESS });
            }
        }
    }
}