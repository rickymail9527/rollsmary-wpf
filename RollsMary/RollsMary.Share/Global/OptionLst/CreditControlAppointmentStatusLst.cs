using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditControlAppointmentStatusLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_ALL = new List<Option>();
        static CreditControlAppointmentStatusLst() {

            __lst.Add(new Option() { Key = "NONE", Title = Lang.type_ccAppStatus_NONE });
            __lst.Add(new Option() { Key = "SUGGEST", Title = Lang.type_ccAppStatus_SUGGEST });
            __lst.Add(new Option() { Key = "INPROGRESS", Title = Lang.type_ccAppStatus_INPROGRESS });
            __lst.Add(new Option() { Key = "REJECT", Title = Lang.txtReject });
            __lst.Add(new Option() { Key = "FAIL", Title = Lang.type_ccAppStatus_FAIL });
            __lst.Add(new Option() { Key = "SUCCESS", Title = Lang.type_ccAppStatus_SUCCESS });
            
            
            __lst_ALL.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lst_ALL.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_ALL { get { return __lst_ALL; } }
    }
}
