using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreidtControlAppointmentTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreidtControlAppointmentTypeLst() {
            __lst.Add(new Option() { Key = "CREDIT", Title = Lang.txtCashType_Credit });
            __lst.Add(new Option() { Key = "ADD", Title = Lang.txtAddAmt });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}