using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class MDApplyOptLst {
        private static List<Option> _lst = new List<Option>();

        static MDApplyOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "FIRST", Title = Lang.txtFirstApplyCredit });
            _lst.Add(new Option() { Key = "EXTEND", Title = Lang.txtExtendCredit });
            _lst.Add(new Option() { Key = "REDUCE", Title = Lang.txtReduceCredit });
            _lst.Add(new Option() { Key = "STOPM", Title = Lang.txtStopM });
            _lst.Add(new Option() { Key = "WORK", Title = Lang.txtApplyWorkingRolling });
            _lst.Add(new Option() { Key = "DISCOUNT", Title = Lang.txtDiscountCondition });
            _lst.Add(new Option() { Key = "ADUST", Title = Lang.txtAdjustComm });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}

