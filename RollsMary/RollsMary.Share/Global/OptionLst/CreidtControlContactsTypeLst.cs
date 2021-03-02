using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreidtControlContactsTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreidtControlContactsTypeLst() {
            //__lst.Add(new Option() { Key = "DATE", Title = Lang.txtDate });
            __lst.Add(new Option() { Key = "METTING", Title = Lang.txtMeeting });
            __lst.Add(new Option() { Key = "PHONE", Title = Lang.txtPhone });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}