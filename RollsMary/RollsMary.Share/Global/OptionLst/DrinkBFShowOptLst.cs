using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class DrinkBFShowOptLst {
        private static List<Option> _lst = new List<Option>();

        static DrinkBFShowOptLst() {
            _lst.Add(new Option() { Key = "A", Title = Lang.global_txtAll });
            _lst.Add(new Option() { Key = "S", Title = Lang.txtShowUsed });
            _lst.Add(new Option() { Key = "O", Title = Lang.txtShowOutstandAmt });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}