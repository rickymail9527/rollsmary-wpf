using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class IVRCurrCodeOptLst {
        private static List<Option> _lst = new List<Option>();

        static IVRCurrCodeOptLst() {
            _lst.Add(new Option() { Key = "CNY", Title = "RMB" });
            _lst.Add(new Option() { Key = "HKD", Title = "HKD" });
            _lst.Add(new Option() { Key = "PHP", Title = "PHP" });
            _lst.Add(new Option() { Key = "KRW", Title = "KRW" });
            _lst.Add(new Option() { Key = "AUD", Title = "AUD" });
            _lst.Add(new Option() { Key = "USD", Title = "USD" });
            _lst.Add(new Option() { Key = "VND", Title = "VND" });
            _lst.Add(new Option() { Key = "TWD", Title = "TWD" });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
