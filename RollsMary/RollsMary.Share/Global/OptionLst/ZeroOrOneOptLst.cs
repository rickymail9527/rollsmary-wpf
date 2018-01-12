using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ZeroOrOneOptLst {
        private static List<Option> __lst = new List<Option>();

        static ZeroOrOneOptLst() {
            __lst.Add(new Option() { Key = "0", Title = "0" });
            __lst.Add(new Option() { Key = "1", Title = "1" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}