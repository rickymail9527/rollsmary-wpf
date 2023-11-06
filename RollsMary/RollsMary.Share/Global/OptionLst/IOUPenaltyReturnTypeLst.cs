using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IOUPenaltyReturnTypeLst {
        private static List<Option> _lst = new List<Option>();

        static IOUPenaltyReturnTypeLst() {
            _lst.Add(new Option() { Key = "REPAYMENT", Title = Lang.typeIOUPenaltyReturnType_REPAYMENT });
            _lst.Add(new Option() { Key = "EXEMPT", Title = Lang.typeIOUPenaltyReturnType_EXEMPT });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}