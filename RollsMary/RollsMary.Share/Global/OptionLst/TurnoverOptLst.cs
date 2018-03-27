
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class TurnoverOptLst {
        private static List<Option> _lst = new List<Option>();

        static TurnoverOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "EMAIL", Title = "500" + Lang.global_txt10k + Lang.txtBelow });
            _lst.Add(new Option() { Key = "SMS", Title = "500" + Lang.global_txt10k + " - 1000" + Lang.global_txt10k });
            _lst.Add(new Option() { Key = "WECHAT", Title = "1100" + Lang.global_txt10k + " - 5000" + Lang.global_txt10k });
            _lst.Add(new Option() { Key = "WECHAT", Title = "5100" + Lang.global_txt10k + " - 9000" + Lang.global_txt10k });
            _lst.Add(new Option() { Key = "WECHAT", Title = "9100" + Lang.global_txt10k + " - 1" + Lang.hundredm });
            _lst.Add(new Option() { Key = "WECHAT", Title = "1" + Lang.hundredm + " - 3" + Lang.hundredm });
            _lst.Add(new Option() { Key = "WECHAT", Title = "6" + Lang.hundredm + " - 10" + Lang.hundredm });
            _lst.Add(new Option() { Key = "WECHAT", Title = "10" + Lang.hundredm + Lang.txtAbove });



        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}




