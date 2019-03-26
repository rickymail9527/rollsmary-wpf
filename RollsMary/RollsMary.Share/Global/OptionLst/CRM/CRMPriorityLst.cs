using System.Collections.Generic;
using RollsMary.Share.Models;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMPriorityLst {
        private static List<Option> __lst = new List<Option>();
        static CRMPriorityLst() {            
            __lst.Add(new Option { Title = "1", Key = "1" });
            __lst.Add(new Option { Title = "2", Key = "2" });
            __lst.Add(new Option { Title = "3", Key = "3" });
            __lst.Add(new Option { Title = "4", Key = "4" });
            __lst.Add(new Option { Title = "5", Key = "5" });
            __lst.Add(new Option { Title = "6", Key = "6" });

}

        public static List<Option> Options { get { return __lst; } }
    }



}
