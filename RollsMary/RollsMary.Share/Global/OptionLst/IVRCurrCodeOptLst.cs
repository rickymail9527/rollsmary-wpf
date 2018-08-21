using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class IVRCurrCodeOptLst {
        private static List<Option> _lst = new List<Option>();

        static IVRCurrCodeOptLst() {
            //_lst.Add(new Option() { Key = "CNY", Title = "CNY" });
            //_lst.Add(new Option() { Key = "HKD", Title = "HKD" });
            //_lst.Add(new Option() { Key = "PHP", Title = "PHP" });
            //_lst.Add(new Option() { Key = "KRW", Title = "KRW" });
            //_lst.Add(new Option() { Key = "AUD", Title = "AUD" });
            //_lst.Add(new Option() { Key = "USD", Title = "USD" });
            //_lst.Add(new Option() { Key = "VND", Title = "VND" });
            //_lst.Add(new Option() { Key = "TWD", Title = "TWD" });
            SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == LoginInfo.wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lst.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));//2018-08-10改用場館貨幣
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
