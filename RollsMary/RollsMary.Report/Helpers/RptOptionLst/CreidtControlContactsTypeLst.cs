using RollsMary.Base.Model;
using RollsMary.Base.Helpers;
using RollsMary.Report.Helpers.RptOptionLst;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class CreidtControlContactsTypeLst : OptionLstBase {
        public CreidtControlContactsTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.All });
                Options.Add(new Option() { Key = "METTING", Title = Lang.txtMeeting });
                Options.Add(new Option() { Key = "PHONE", Title = Lang.txtPhone });
                Options.Add(new Option() { Key = "CEO", Title = Lang.txtCEO });
                Options.Add(new Option() { Key = "CENTRAL", Title = Lang.global_btnCentralAuth });
                Options.Add(new Option() { Key = "CEOCENTRAL", Title = Lang.txtCEO_CENTRAL });

            }
        }
    }
}