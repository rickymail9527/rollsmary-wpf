using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class MDApplyOptLst {
        private static List<Option> _lst = new List<Option>();

        static MDApplyOptLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            _lst.Add(new Option() { Key = "A", Title = Lang.txtFirstApplyCredit });
            _lst.Add(new Option() { Key = "B", Title = Lang.txtExtendCredit });
            _lst.Add(new Option() { Key = "C", Title = Lang.txtReduceCredit });
            _lst.Add(new Option() { Key = "D", Title = Lang.txtStopM });
            _lst.Add(new Option() { Key = "E", Title = Lang.txtApplyWorkingRolling });
            _lst.Add(new Option() { Key = "F", Title = Lang.txtDiscountCondition });
            _lst.Add(new Option() { Key = "G", Title = Lang.txtAdjustComm });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}

