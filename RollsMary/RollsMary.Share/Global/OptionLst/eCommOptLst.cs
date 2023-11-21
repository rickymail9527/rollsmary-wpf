using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class eCommOptLst {
        private static List<Option> _lst = new List<Option>();

        static eCommOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "EMAIL", Title = Lang.txtEmail });
            _lst.Add(new Option() { Key = "SMS", Title = Lang.txtSMS });
            _lst.Add(new Option() { Key = "QQ", Title = "QQ" });
            _lst.Add(new Option() { Key = "WECHAT", Title = Lang.wWeChat });
            _lst.Add(new Option() { Key = "WHATSAPP", Title = "WhatsApp" });
            _lst.Add(new Option() { Key = "LINE", Title = "LINE" });


        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}


