using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst.Pit {

    public class RequestTranTypeLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _CheckInlst = new List<Option>();
        private static List<Option> _Cagelst = new List<Option>();
        /*
        出佣       PAYCOMM
        存款       DEPOSIT
        取款       WITHDRAWAL
        轉賬       TRANSFER
        加彩       ADDCAPITAL
        入場   CHECKIN
        */

        static RequestTranTypeLst() {
            _lst.Add(new Option() { Key = "PAYCOMM", Title = Lang.txtPayComm });
            _lst.Add(new Option() { Key = "DEPOSIT", Title = Lang.txtDeposit });
            _lst.Add(new Option() { Key = "WITHDRAWAL", Title = Lang.txtWithdrawal });
            _lst.Add(new Option() { Key = "TRANSFER", Title = Lang.txtTransfer });
            _lst.Add(new Option() { Key = "ADDCAPITAL", Title = Lang.txtAddCapital });
            _lst.Add(new Option() { Key = "CHECKIN", Title = Lang.txtCheckIn });
            _lst.Add(new Option() { Key = "RETURN", Title = Lang.txtRepayment_action });

            _Cagelst.Add(new Option() { Key = "PAYCOMM", Title = Lang.txtPayComm });
            _Cagelst.Add(new Option() { Key = "DEPOSIT", Title = Lang.txtDeposit });
            _Cagelst.Add(new Option() { Key = "WITHDRAWAL", Title = Lang.txtWithdrawal });
            _Cagelst.Add(new Option() { Key = "TRANSFER", Title = Lang.txtTransfer });
            _Cagelst.Add(new Option() { Key = "ADDCAPITAL", Title = Lang.txtAddCapital });
            _Cagelst.Add(new Option() { Key = "RETURN", Title = Lang.txtRepayment_action });

            _CheckInlst.Add(new Option() { Key = "CHECKIN", Title = Lang.txtCheckIn });
        }

        public static List<Option> Options { get { return _lst; } }
        public static List<Option> CheckInOptions { get { return _CheckInlst; } }
        public static List<Option> CageOptions { get { return _Cagelst; } }

    }
}
