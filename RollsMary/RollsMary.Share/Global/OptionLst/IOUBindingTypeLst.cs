using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IOUBindingTypeLst {
        private static List<Option> _lst = new List<Option>();

        static IOUBindingTypeLst() {
            _lst.Add(new Option() { Key = "BPLAY", Title = Lang.typeBPLAY_Core });
            _lst.Add(new Option() { Key = "TELEBET", Title = Lang.global_txtTelB });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}