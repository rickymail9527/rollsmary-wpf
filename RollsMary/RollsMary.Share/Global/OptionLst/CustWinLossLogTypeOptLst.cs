using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CustWinLossLogTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __gamelst = new List<Option>();

        static CustWinLossLogTypeOptLst() {
            __lst.Add(new Option() { Key = null, Title = "" });
            __lst.Add(new Option() { Key = "0", Title = Lang.global_txtGambleTable });
            __lst.Add(new Option() { Key = "1", Title = Lang.txtSeatType });
            __lst.Add(new Option() { Key = "2", Title = Lang.txtSeat });
            __lst.Add(new Option() { Key = "3", Title = Lang.global_txtBookTable });
            __lst.Add(new Option() { Key = "4", Title = Lang.global_txtCustomer });
            __lst.Add(new Option() { Key = "5", Title = Lang.global_txtAgentStaffName });
            __lst.Add(new Option() { Key = "6", Title = Lang.global_txtCustRemark });
            __lst.Add(new Option() { Key = "7", Title = Lang.global_txtLikeRemark });
            __lst.Add(new Option() { Key = "8", Title = Lang.global_txtCapitalRemark });
            __lst.Add(new Option() { Key = "9", Title = Lang.global_txtLeaveRemark });
            __lst.Add(new Option() { Key = "10", Title = Lang.global_txtOperateType });
            __lst.Add(new Option() { Key = "11", Title = Lang.global_txtBettingMethod });

            __lst.Add(new Option() { Key = "12", Title = Lang.action_APPROVEDATA_type + "(" + Lang.wTableCName + Lang.wFollowStaff + ")" });
            __lst.Add(new Option() { Key = "13", Title = Lang.txtReject + "(" + Lang.wTableCName + Lang.wFollowStaff + ")" });
            __lst.Add(new Option() { Key = "14", Title = Lang.action_OPERATESHIFTCUT_type + "(" + Lang.wTableCName + Lang.wFollowStaff + ")" });
            __lst.Add(new Option() { Key = "15", Title = Lang.global_btnCancel + "(" + Lang.wTableCName + Lang.wFollowStaff + ")" });
            __lst.Add(new Option() { Key = "16", Title = Lang.txtNickName });
            __lst.Add(new Option() { Key = "17", Title = Lang.global_btnDelete + Lang.wRefNo });

        }

        public static List<Option> Options { get { return __lst; } }

    }
}