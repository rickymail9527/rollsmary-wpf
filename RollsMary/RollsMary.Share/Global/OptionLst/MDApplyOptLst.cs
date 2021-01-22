using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class MDApplyOptLst {
        private static List<Option> _lst = new List<Option>();

        static MDApplyOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            //_lst.Add(new Option() { Key = "FIRST", Title = Lang.txtFirstApplyCredit });
            //_lst.Add(new Option() { Key = "EXTEND", Title = Lang.txtExtendCredit });
            //_lst.Add(new Option() { Key = "REDUCE", Title = Lang.txtReduceCredit });
            //_lst.Add(new Option() { Key = "STOPM", Title = Lang.txtStopM });
            //_lst.Add(new Option() { Key = "WORK", Title = Lang.txtApplyWorkingRolling });
            //_lst.Add(new Option() { Key = "MONTHRATE", Title = Lang.CreditTypeMonRate });
            //_lst.Add(new Option() { Key = "DISCOUNT", Title = Lang.txtDiscountCondition });
            //_lst.Add(new Option() { Key = "ADUST", Title = Lang.txtAdjustComm });

            _lst.Add(new Option() { Key = "FIRST", Title = Lang.txtFirstApplyCredit });
            _lst.Add(new Option() { Key = "APPSHARES", Title = Lang.txtApplyShares });
            _lst.Add(new Option() { Key = "APPTMPCREDIT", Title = Lang.txtApplyTempCredit });
            _lst.Add(new Option() { Key = "APPCREDITDELAY", Title = Lang.txtApplyTempCreditDelay });
            _lst.Add(new Option() { Key = "APPCREDITEXTEND", Title = Lang.txtApplyExtendCredit });
            _lst.Add(new Option() { Key = "APPCREDITREDUCE", Title = Lang.txtApplyReduceCredit });
            _lst.Add(new Option() { Key = "APPCREDITRECOVER", Title = Lang.txtApplyRestoreCredit });
            _lst.Add(new Option() { Key = "STOPM", Title = Lang.txtStopM });
            _lst.Add(new Option() { Key = "MONTHRATE", Title = Lang.CreditTypeMonRate });
            _lst.Add(new Option() { Key = "DCSHARE", Title = Lang.txtDiscountShareholder });
            _lst.Add(new Option() { Key = "DCSIGNPREIOD", Title = Lang.txtDiscountSignPeriod });
            _lst.Add(new Option() { Key = "DCPOINT70", Title = Lang.txtDiscountPoint70 });
            _lst.Add(new Option() { Key = "DCMB", Title = Lang.txtDiscountMB });
            _lst.Add(new Option() { Key = "DCAREA", Title = Lang.txtDiscountAreaMB });
            _lst.Add(new Option() { Key = "DC45", Title = Lang.txtDiscount45Day });
            _lst.Add(new Option() { Key = "DC90", Title = Lang.txtDiscount90Day });
            _lst.Add(new Option() { Key = "DCCOMM50", Title = Lang.txtDiscountCom50 });
            _lst.Add(new Option() { Key = "DCCOMM100", Title = Lang.txtDiscountCom100 });
            _lst.Add(new Option() { Key = "DCMONTHRATE", Title = Lang.txtDiscountMonthRate });
            _lst.Add(new Option() { Key = "txtDCCASH", Title = Lang.txtDiscountCash });
            _lst.Add(new Option() { Key = "txtDCMBCASH", Title = Lang.txtDiscountMBCash });
            _lst.Add(new Option() { Key = "txtDCSIGNCASH", Title = Lang.txtDiscountSignCash });
            _lst.Add(new Option() { Key = "txtDCSIGNSHARE", Title = Lang.txtDiscountSignShare });
            _lst.Add(new Option() { Key = "OTHERBUSCOOP", Title = Lang.txtOtherBusinessCoop });
            _lst.Add(new Option() { Key = "SPECIALGIFT", Title = Lang.txtSpecialGift });
            _lst.Add(new Option() { Key = "ADJACCTLABEL", Title = Lang.txtAdjAccountLabel });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
