using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ImportanceLst {
        private static List<Option> __lst = new List<Option>();

        static ImportanceLst() {
            __lst.Add(new Option() { Key = "1", Title = "1" });
            __lst.Add(new Option() { Key = "2", Title = "2" });
            __lst.Add(new Option() { Key = "3", Title = "3" });
            __lst.Add(new Option() { Key = "4", Title = "4" });
            __lst.Add(new Option() { Key = "5", Title = "5" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}