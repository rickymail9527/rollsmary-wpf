using System.Collections.Generic;
using RollsMary.Share.Models;

namespace RollsMary.Share.Global.OptionLst {
    public class RollingTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static RollingTypeOptLst() {
            __lst.Add(new Option() { Key = "A", Title = "A" });
            __lst.Add(new Option() { Key = "B", Title = "B" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
