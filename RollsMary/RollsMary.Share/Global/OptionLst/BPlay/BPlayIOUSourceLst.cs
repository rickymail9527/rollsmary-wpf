using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.BPlay {

    public class BPlayRollSourceLst {
        private static List<Option> _lst = new List<Option>();

        static BPlayRollSourceLst() {
            _lst.Add(new Option() { Key = "HOLD_STORE", Title = Lang.typeChip_StoreC });
            _lst.Add(new Option() { Key = "HOLD_MAXIOU", Title = Lang.global_txtShortenMarker });            
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}