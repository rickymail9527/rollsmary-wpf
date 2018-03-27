using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.BPlay {

    public class BPlayStatusLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lst_NotApprove = new List<Option>();
        private static List<Option> _lst_Notconfirm = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        /*
        wStatusBPlay
	    1 設定中
	    2 要求開場
	    3 要求修改
	    4 要求取消
	    5 要求加彩
	    6 要求離場
	    9 已取消
	    10 已離場
	    11 己結算
	    */

        static BPlayStatusLst() {
            _lst.Add(new Option() { Key = "1", Title = Lang.typeStatusBPlay_Setting });
            _lst.Add(new Option() { Key = "2", Title = Lang.typeStatusBPlay_RequestOpenGame });
            _lst.Add(new Option() { Key = "3", Title = Lang.typeStatusBPlay_ReqEdit });
            _lst.Add(new Option() { Key = "4", Title = Lang.typeStatusBPlay_ReqCancel });
            _lst.Add(new Option() { Key = "5", Title = Lang.typeStatusBPlay_ReqAddCapital });
            _lst.Add(new Option() { Key = "6", Title = Lang.typeStatusBPlay_RequestExit });
            _lst.Add(new Option() { Key = "9", Title = Lang.typeStatusBPlay_Cancel });
            _lst.Add(new Option() { Key = "10", Title = Lang.typeStatusBPlay_Exit });
            _lst.Add(new Option() { Key = "11", Title = Lang.typeStatusBPlay_Settle });

            _lst_NotApprove.Add(new Option() { Key = "2", Title = Lang.typeStatusBPlay_RequestOpenGame });
            _lst_NotApprove.Add(new Option() { Key = "3", Title = Lang.typeStatusBPlay_ReqEdit });
            _lst_NotApprove.Add(new Option() { Key = "4", Title = Lang.typeStatusBPlay_ReqCancel });
            _lst_NotApprove.Add(new Option() { Key = "5", Title = Lang.typeStatusBPlay_ReqAddCapital });
            _lst_NotApprove.Add(new Option() { Key = "6", Title = Lang.typeStatusBPlay_RequestExit });

            _lst_Notconfirm.Add(new Option() { Key = "1", Title = Lang.typeStatusBPlay_Setting });
            _lst_Notconfirm.Add(new Option() { Key = "2", Title = Lang.typeStatusBPlay_RequestOpenGame });
            //_lst_Notconfirm.Add(new Option() { Key = "4", Title = Lang.typeStatusBPlay_ReqCancel });

            _lstAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
            _lstAll.AddRange(_lst);
        }

        public static List<Option> Options { get { return _lst; } }
        public static List<Option> Options_NotApp { get { return _lst_NotApprove; } }
        public static List<Option> Options_Notconfirm { get { return _lst_Notconfirm; } }

        public static List<Option> Options_All {
            get {
                return _lstAll;
            }
        }
    }
}