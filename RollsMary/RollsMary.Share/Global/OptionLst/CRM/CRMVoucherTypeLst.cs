using System.Collections.Generic;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMVoucherTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        
        static CRMVoucherTypeLst() {
            __lst.Add(new Option { Title = "消費券", Key = "1" });
            __lst.Add(new Option { Title = "食卡", Key = "2" });
            __lst.Add(new Option { Title = "BTM消費券", Key = "3" });

            __lstAll = __lst;
            __lstAll.Insert(0, new Option { Title = string.Empty, Key = " " });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }



}