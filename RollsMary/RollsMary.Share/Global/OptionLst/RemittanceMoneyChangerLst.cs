using System.Collections.Generic;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class RemittanceMoneyChangerLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static RemittanceMoneyChangerLst() {
            List<Option> list = new List<Option>();

            string alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

            foreach (char m in alphabet)
                __lst.Add(new Option { Key = m.ToString(), Title = m.ToString() });

            __lst.Add(new Option { Key = "OTHER", Title = "OTHER" });

            __lstAll = __lst;
            __lstAll.Insert(0, new Option { Title = string.Empty, Key = string.Empty });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }



}