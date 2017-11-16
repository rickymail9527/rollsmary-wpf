using System.Collections.Generic;
using RollsMary.Share.Models;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMContactTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CRMContactTypeLst() {
            //__lst.Add(new Option { Title = string.Empty, Key = "0" });
            __lst.Add(new Option { Title = "部門公電", Key = "1" });
            __lst.Add(new Option { Title = "個人公電", Key = "2" });
            __lst.Add(new Option { Title = "部門總機", Key = "3" });
            __lst.Add(new Option { Title = "部門電郵", Key = "4" });
            __lst.Add(new Option { Title = "車務SMS", Key = "5" });
            __lst.Add(new Option { Title = "客服SMS", Key = "6" });

        }

        public static List<Option> Options { get { return __lst; } }
    }



}
