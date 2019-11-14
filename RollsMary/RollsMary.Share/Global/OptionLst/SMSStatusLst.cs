using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSStatusLst {
        private static List<Option> _lst = new List<Option>();

        static SMSStatusLst() {
            _lst.Add(new Option() { Key = "Q", Title = Lang.global_btnSend });
            _lst.Add(new Option() { Key = "H", Title = Lang.global_btnHold });
            _lst.Add(new Option() { Key = "C", Title = Lang.txtNeedNotSend });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}