using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class LangOpLst {

        private static List<Option> _lst = new List<Option>();

        static LangOpLst() {

            _lst.Add(new Option() { Key = "CN", Title = Lang.txtCN });
            _lst.Add(new Option() { Key = "EN", Title = Lang.txtENG });
            _lst.Add(new Option() { Key = "MD", Title = Lang.txtMD });
            _lst.Add(new Option() { Key = "VN", Title = Lang.txtVN });
            _lst.Add(new Option() { Key = "TH", Title = Lang.txtTH });
            _lst.Add(new Option() { Key = "JP", Title = Lang.txtJP });
            _lst.Add(new Option() { Key = "KR", Title = Lang.txtKR });


        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
