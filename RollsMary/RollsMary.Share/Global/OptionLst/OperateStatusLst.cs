using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class OperateStatusLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lst_Notconfirm = new List<Option>();
        private static List<Option> _lst_NotApprove = new List<Option>();
        private static List<Option> _lst_NotconFrmOpn = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        private static List<Option> _lst_Follow = new List<Option>();

        static OperateStatusLst() {
            _lst.Add(new Option() { Key = "1", Title = DbLang.wStatusOperateSetting });
            _lst.Add(new Option() { Key = "2", Title = DbLang.wStatusOperateRequestOpenGame });
            _lst.Add(new Option() { Key = "3", Title = DbLang.wStatusOperateReqEdit });
            _lst.Add(new Option() { Key = "7", Title = Lang.typeStatusOperate_SectionRatioEdit });
            _lst.Add(new Option() { Key = "27", Title = Lang.typeStatusOperate_SectionRatioEdit });
            _lst.Add(new Option() { Key = "4", Title = DbLang.wStatusOperateReqCancel });
            _lst.Add(new Option() { Key = "5", Title = DbLang.wStatusOperateReqAddCapital });
            _lst.Add(new Option() { Key = "6", Title = DbLang.wStatusOperateRequestExit });
            _lst.Add(new Option() { Key = "8", Title = DbLang.wStatusOperateSentExitSMS });
            _lst.Add(new Option() { Key = "9", Title = DbLang.wStatusOperateCancel });
            _lst.Add(new Option() { Key = "10", Title = DbLang.wStatusOperateExit });
            _lst.Add(new Option() { Key = "11", Title = DbLang.wStatusOperateSettle });

            _lst_Notconfirm.Add(new Option() { Key = "1", Title = Lang.typeStatusBPlay_Setting });
            _lst_Notconfirm.Add(new Option() { Key = "2", Title = Lang.typeStatusBPlay_RequestOpenGame });
            _lst_Notconfirm.Add(new Option() { Key = "4", Title = Lang.typeStatusBPlay_ReqCancel });

            _lst_NotApprove.Add(new Option() { Key = "2", Title = Lang.typeStatusBPlay_RequestOpenGame });
            _lst_NotApprove.Add(new Option() { Key = "3", Title = Lang.typeStatusBPlay_ReqEdit });
            //要求修改佔成
            _lst_NotApprove.Add(new Option() { Key = "7", Title = Lang.typeStatusOperate_SectionRatioEdit });
            _lst_NotApprove.Add(new Option() { Key = "4", Title = Lang.typeStatusBPlay_ReqCancel });
            _lst_NotApprove.Add(new Option() { Key = "5", Title = Lang.typeStatusBPlay_ReqAddCapital });
            _lst_NotApprove.Add(new Option() { Key = "6", Title = Lang.typeStatusBPlay_RequestExit });

            //從要求修改轉為設定中
            _lst_NotconFrmOpn.Add(new Option() { Key = "1", Title = Lang.typeStatusBPlay_Setting });
            _lst_NotconFrmOpn.Add(new Option() { Key = "2", Title = Lang.typeStatusBPlay_RequestOpenGame });
            _lst_NotconFrmOpn.Add(new Option() { Key = "3", Title = Lang.typeStatusBPlay_ReqEdit });
            _lst_NotconFrmOpn.Add(new Option() { Key = "7", Title = Lang.typeStatusOperate_SectionRatioEdit });
            _lst_NotconFrmOpn.Add(new Option() { Key = "4", Title = Lang.typeStatusBPlay_ReqCancel });
            _lst_NotconFrmOpn.Add(new Option() { Key = "5", Title = Lang.typeStatusBPlay_ReqAddCapital });
            _lst_NotconFrmOpn.Add(new Option() { Key = "6", Title = Lang.typeStatusBPlay_RequestExit });

            //在場: 3,4,5,6,7,8 離場: 10,11
            _lst_Follow.Add(new Option() { Key = "1", Title = DbLang.wStatusOperateSetting });
            _lst_Follow.Add(new Option() { Key = "2", Title = DbLang.wStatusOperateRequestOpenGame });
            _lst_Follow.Add(new Option() { Key = "3", Title = Lang.global_btnStatusAOnly });
            _lst_Follow.Add(new Option() { Key = "4", Title = Lang.global_btnStatusAOnly });
            _lst_Follow.Add(new Option() { Key = "5", Title = Lang.global_btnStatusAOnly });
            _lst_Follow.Add(new Option() { Key = "6", Title = Lang.global_btnStatusAOnly });
            _lst_Follow.Add(new Option() { Key = "7", Title = Lang.global_btnStatusAOnly });
            _lst_Follow.Add(new Option() { Key = "8", Title = Lang.global_btnStatusAOnly });
            _lst_Follow.Add(new Option() { Key = "9", Title = DbLang.wStatusOperateCancel });
            _lst_Follow.Add(new Option() { Key = "10", Title = Lang.global_btnCheckOut });
            _lst_Follow.Add(new Option() { Key = "11", Title = Lang.global_btnCheckOut });
            _lst_Follow.Add(new Option() { Key = "27", Title = Lang.global_btnStatusAOnly });
        }

        public static List<Option> Options { get { return _lst; } }

        public static List<Option> Options_NotApprove { get { return _lst_NotApprove; } }

        public static List<Option> Options_Notconfirm { get { return _lst_Notconfirm; } }
        public static List<Option> Options_NotconFrmOpn { get { return _lst_NotconFrmOpn; } }

        public static List<Option> OptionsAll {
            get {
                if (_lst.Count > 0 && _lstAll.Count == 0) {
                    foreach (Option _item in _lst) {
                        _lstAll.Add(_item);
                    }
                    _lstAll.Add(new Option() { Key = "All", Title = Lang.global_txtSelectAll });
                }
                return _lstAll;
            }
        }

        public static List<Option> Options_Follow { get { return _lst_Follow; } }
    }
}