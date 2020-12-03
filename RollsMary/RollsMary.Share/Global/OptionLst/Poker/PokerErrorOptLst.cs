using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerErrorOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        private static List<Option> _lstAllEmpty = new List<Option>();

        static PokerErrorOptLst() {

            __lst.Add(new Option() { Key = "990", Title = "LoginID and LoginPW cannot be null", wDescr = Lang.txtPokerErrorMsg_990 });
            __lst.Add(new Option() { Key = "991", Title = "AgentCodeIn cannot be null", wDescr = Lang.txtPokerErrorMsg_991 });
            __lst.Add(new Option() { Key = "992", Title = "EventID or TableID cannot be null", wDescr = Lang.txtPokerErrorMsg_992 });
            __lst.Add(new Option() { Key = "993", Title = "EventID cannot be null", wDescr = Lang.txtPokerErrorMsg_993 });
            __lst.Add(new Option() { Key = "994", Title = "RoomID and TableID cannot be null", wDescr = Lang.txtPokerErrorMsg_994 });
            __lst.Add(new Option() { Key = "995", Title = "EventID cannot be null", wDescr = Lang.txtPokerErrorMsg_995 });
            __lst.Add(new Option() { Key = "996", Title = "PokerInsRowID cannot be null", wDescr = Lang.txtPokerErrorMsg_996 });
            __lst.Add(new Option() { Key = "997", Title = "EventID and PokerInsRowID cannot be null", wDescr = Lang.txtPokerErrorMsg_997 });
            __lst.Add(new Option() { Key = "998", Title = "TableID cannot be null", wDescr = Lang.txtPokerErrorMsg_998 });
            __lst.Add(new Option() { Key = "1001", Title = "Record has existed", wDescr = Lang.txtPokerErrorMsg_1001 });
            __lst.Add(new Option() { Key = "1002", Title = "There is not poker game going process", wDescr = Lang.txtPokerErrorMsg_1002 });
            __lst.Add(new Option() { Key = "423", Title = Lang.POKER_msgWrongOldPassword, wDescr = Lang.POKER_msgWrongOldPassword });
            __lst.Add(new Option() { Key = "424", Title = Lang.POKER_msgResetPasswordError, wDescr = Lang.POKER_msgResetPasswordError });
            __lst.Add(new Option() { Key = "425", Title = Lang.POKER_msgNewPasswordNotSame, wDescr = Lang.POKER_msgNewPasswordNotSame });
            __lst.Add(new Option() { Key = "426", Title = Lang.POKER_msgSameWithOldPassword, wDescr = Lang.POKER_msgSameWithOldPassword });
            __lst.Add(new Option() { Key = "427", Title = Lang.POKER_msgMissingData, wDescr = Lang.POKER_msgMissingData });




            _lstAll.Add(new Option() { Key = "0", Title = Lang.typeCompAll });
            _lstAll.AddRange(__lst);

            _lstAllEmpty.Add(new Option() { Key = "", Title = string.Empty });
            _lstAllEmpty.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_All {
            get {
                return _lstAll;
            }
        }

        public static List<Option> Options_AllEmpty {
            get {
                return _lstAllEmpty;
            }
        }

        public string GetErrorMsgByCode(string errorCode) {
            string _errorMsg = _lstAll.Where(x => x.Key == errorCode).ToList().FirstOrDefault().Title;
            if (!string.IsNullOrEmpty(_errorMsg)) {
                return _errorMsg;
            } else {
                return "";
            }
        }

        public string GetErrorMsgDesrByCode(string errorCode) {
            string _errorMsg = _lstAll.Where(x => x.Key == errorCode).ToList().FirstOrDefault().wDescr;
            if (!string.IsNullOrEmpty(_errorMsg)) {
                return _errorMsg;
            } else {
                return "";
            }
        }
    }
}
