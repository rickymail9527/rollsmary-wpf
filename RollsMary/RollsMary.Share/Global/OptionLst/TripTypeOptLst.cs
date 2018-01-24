using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TripTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static TripTypeOptLst() {
            __lst.Add(new Option() { Key = "GAMING", Title = Lang.ROLL });
            __lst.Add(new Option() { Key = "TRAVEL", Title = Lang.txtTravel });

            __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstAll.AddRange(__lst);

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> AllOptions { get { return __lstAll; } }
    }
}
