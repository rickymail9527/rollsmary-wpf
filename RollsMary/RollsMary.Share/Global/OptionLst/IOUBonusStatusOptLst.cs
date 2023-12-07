using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IOUBonusStatusOptLst {
        private static List<Option> _lst = new List<Option>();

        static IOUBonusStatusOptLst() {
            _lst.Add(new Option() { Key = "A", Title = Lang.IOUBonusStatusA });
            _lst.Add(new Option() { Key = "P", Title = Lang.IOUBonusStatusP });
            _lst.Add(new Option() { Key = "H", Title = Lang.IOUBonusStatusH });
            _lst.Add(new Option() { Key = "C", Title = Lang.IOUBonusStatusC });
            _lst.Add(new Option() { Key = "I", Title = Lang.IOUBonusStatusI });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}