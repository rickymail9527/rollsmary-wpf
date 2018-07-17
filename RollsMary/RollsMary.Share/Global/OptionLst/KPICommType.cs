using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class KPICommType {
        private static List<Option> _lst = new List<Option>();

        static KPICommType() {

            _lst.Add(new Option() { Key = "CASH", Title = Lang.RollTypeCodeCash });
            _lst.Add(new Option() { Key = "MARKER", Title = "IOU" });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}

