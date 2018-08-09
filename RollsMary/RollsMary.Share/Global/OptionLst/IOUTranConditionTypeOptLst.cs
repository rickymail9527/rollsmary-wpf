using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IOUTranConditionTypeOptLst {
        private static List<Option> _lst = new List<Option>();

        static IOUTranConditionTypeOptLst() {
            _lst.Add(new Option() { Key = "NORMAL", Title = Lang.wConditionTypeNormal });
            _lst.Add(new Option() { Key = "30DAY", Title = Lang.wConditionType30Day });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}