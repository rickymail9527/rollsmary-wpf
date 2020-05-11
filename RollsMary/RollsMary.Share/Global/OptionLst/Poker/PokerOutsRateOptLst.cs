using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {

    public class PokerOutsRateOptLst {
        private static List<Option> _lst = new List<Option>();

        static PokerOutsRateOptLst() {
            _lst.Add(new Option() { Key = "1", Title = "31" });
            _lst.Add(new Option() { Key = "2", Title = "16" });
            _lst.Add(new Option() { Key = "3", Title = "10" });
            _lst.Add(new Option() { Key = "4", Title = "8" });
            _lst.Add(new Option() { Key = "5", Title = "6" });
            _lst.Add(new Option() { Key = "6", Title = "5" });
            _lst.Add(new Option() { Key = "7", Title = "4" });
            _lst.Add(new Option() { Key = "8", Title = "3.5" });
            _lst.Add(new Option() { Key = "9", Title = "3" });
            _lst.Add(new Option() { Key = "10", Title = "2.5" });
            _lst.Add(new Option() { Key = "11", Title = "2.3" });
            _lst.Add(new Option() { Key = "12", Title = "2" });
            _lst.Add(new Option() { Key = "13", Title = "1.8" });
            _lst.Add(new Option() { Key = "14", Title = "1.6" });
            _lst.Add(new Option() { Key = "15", Title = "1.4" });
            _lst.Add(new Option() { Key = "16", Title = "1.3" });
            _lst.Add(new Option() { Key = "17", Title = "1.2" });
            _lst.Add(new Option() { Key = "18", Title = "1.1" });
            _lst.Add(new Option() { Key = "19", Title = "1" });
            _lst.Add(new Option() { Key = "20", Title = "0.8" });


        }

        public static List<Option> Options { get { return _lst; } }

    }
}
