using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSStatus {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static SMSStatus() {
            _lst.Add(new Option() { Key = "O", Title = Lang.txtSMSStatus_O });
            _lst.Add(new Option() { Key = "T", Title = Lang.txtSMSStatus_T });
            _lst.Add(new Option() { Key = "F", Title = Lang.txtSMSStatus_F });
            _lst.Add(new Option() { Key = "C1", Title = Lang.txtSMSStatus_C1 });
            _lst.Add(new Option() { Key = "A1", Title = Lang.txtSMSStatus_A1 });
            _lst.Add(new Option() { Key = "R", Title = Lang.txtRequestNotSend });
            _lst.Add(new Option() { Key = "N", Title = Lang.txtNotSend });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (_lst.Count > 0 && _lstAll.Count == 0) {
                    _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                    _lstAll.AddRange(_lst);
                }
                return _lstAll;
            }
        }
    }
}