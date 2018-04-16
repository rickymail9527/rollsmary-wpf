using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class PlaceSMSStatusOpt {
        private static List<Option> _lst = new List<Option>();
        //private static List<Option> _lstAll = new List<Option>();

        static PlaceSMSStatusOpt() {
            _lst.Add(new Option() { Key = "O", Title = Lang.txtNotYetSend });
            _lst.Add(new Option() { Key = "C", Title = Lang.txtAlreadySend });
            _lst.Add(new Option() { Key = "A", Title = Lang.global_txtAll });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        //public static List<Option> OptionsAll {
        //    get {
        //        if (_lst.Count > 0 && _lstAll.Count == 0) {
        //            _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
        //            _lstAll.AddRange(_lst);
        //        }
        //        return _lstAll;
        //    }
        //}
    }
}
