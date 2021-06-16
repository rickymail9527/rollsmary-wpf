using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {

    public class PokerSeatNumberList {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __clstAll = new List<Option>();

        static PokerSeatNumberList() {
            __lst.Add(new Option() { Key = "1", Title = "1" });
            __lst.Add(new Option() { Key = "2", Title = "2" });
            __lst.Add(new Option() { Key = "3", Title = "3" });
            __lst.Add(new Option() { Key = "5", Title = "5" });
            __lst.Add(new Option() { Key = "6", Title = "6" });
            __lst.Add(new Option() { Key = "7", Title = "7" });
            __lst.Add(new Option() { Key = "8", Title = "8" });
            __lst.Add(new Option() { Key = "9", Title = "9" });
            __lst.Add(new Option() { Key = "10", Title = "10" });
            __lst.Add(new Option() { Key = "11", Title = "11" });
            __lst.Add(new Option() { Key = "12", Title = "12" });
            __clstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __clstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __clstAll; } }
    }
}
