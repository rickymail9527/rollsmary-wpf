using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class InstantTypeOptLst {
        private static List<Option> _lst = new List<Option>();

        static InstantTypeOptLst() {
            _lst.Add(new Option() { Key = "D", Title = Lang.txtAllotment });
            _lst.Add(new Option() { Key = "I", Title = Lang.txtPersonal });
            _lst.Add(new Option() { Key = "D1", Title = Lang.txtWithDownLv });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
