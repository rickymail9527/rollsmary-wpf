using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ReadCardOrActCodeOptLst {
        private static List<Option> __lst = new List<Option>();

        static ReadCardOrActCodeOptLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.wActionCode });
            __lst.Add(new Option() { Key = "2", Title = Lang.btnReadCard });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}