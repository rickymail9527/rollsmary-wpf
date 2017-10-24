using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TripTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static TripTypeOptLst() {
            __lst.Add(new Option() { Key = "ROLLING", Title = Lang.ROLL });
            __lst.Add(new Option() { Key = "TRAVEL", Title = Lang.txtTravel });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
