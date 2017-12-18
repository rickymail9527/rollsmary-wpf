using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class IOUTypeColorList {
        public static List<Option> __lst = new List<Option>();
        static IOUTypeColorList() {
            __lst.Add(new Option() { Key = "借", Title = "#d1a60e" });
            __lst.Add(new Option() { Key = "還", Title = "#2fd89d" });

        }

        public static List<Option> Options {
            get { return __lst; }
        }
    }
}
