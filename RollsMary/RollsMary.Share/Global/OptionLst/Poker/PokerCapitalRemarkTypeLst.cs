using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {

    public class PokerCapitalRemarkTypeLst {
        private static List<Option> __lst = new List<Option>();

        static PokerCapitalRemarkTypeLst() {
            __lst.Add(new Option() { Key = "C", Title = "C" });
            __lst.Add(new Option() { Key = "CA", Title = "現" });
            __lst.Add(new Option() { Key = "CC", Title = "卡C" });
            __lst.Add(new Option() { Key = "CCRD", Title = "碌卡" });
            __lst.Add(new Option() { Key = "CH", Title = "泥" });
            __lst.Add(new Option() { Key = "CMM", Title = "公司MM" });
            __lst.Add(new Option() { Key = "M", Title = "M" });
            __lst.Add(new Option() { Key = "MM", Title = "MM" });
            __lst.Add(new Option() { Key = "PC", Title = "Poker碼(卡C)" });
            __lst.Add(new Option() { Key = "PM", Title = "Poker碼(M)" });
            __lst.Add(new Option() { Key = "WC", Title = "WC" });
            __lst.Add(new Option() { Key = "WKC", Title = "工作碼(卡C)" });
            __lst.Add(new Option() { Key = "WKM", Title = "工作碼(M)" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
