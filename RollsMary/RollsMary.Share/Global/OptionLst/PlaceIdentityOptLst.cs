using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class PlaceIdentityOptLst {
        private static List<Option> __lst = new List<Option>();

        static PlaceIdentityOptLst() {
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.txtAgent });
            __lst.Add(new Option() { Key = "CUSTOMER", Title = Lang.txtCustomer });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
