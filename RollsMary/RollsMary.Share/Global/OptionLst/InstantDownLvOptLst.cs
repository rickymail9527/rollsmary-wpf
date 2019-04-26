using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class InstantDownLvOptLst {
        private static List<Option> _lst = new List<Option>();

        static InstantDownLvOptLst() {
            _lst.Add(new Option() { Key = "Y", Title = Lang.txtWithDownLv });
            _lst.Add(new Option() { Key = "N", Title = Lang.txtPersonal });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
