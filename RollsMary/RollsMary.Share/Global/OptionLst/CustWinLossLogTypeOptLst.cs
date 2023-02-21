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

            __lst.Add(new Option() { Key = "18", Title = Lang.global_New + Lang.txtCheckIn });
            __lst.Add(new Option() { Key = "19", Title = Lang.txtOutSite });

            //Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 20171016
            __lst.Add(new Option() { Key = "20", Title = Lang.global_txtIpadWinLoss });
            __lst.Add(new Option() { Key = "21", Title = Lang.global_txtIpadStatus });
            __lst.Add(new Option() { Key = "22", Title = Lang.global_txtIpadEndTime });
            __lst.Add(new Option() { Key = "23", Title = Lang.global_txtIpadRemark });
            __lst.Add(new Option() { Key = "24", Title = Lang.global_txtIpadCapitalRemark });
            __lst.Add(new Option() { Key = "25", Title = Lang.global_txtIpadLeaveRemark });

        }

        public static List<Option> Options { get { return __lst; } }

    }
}