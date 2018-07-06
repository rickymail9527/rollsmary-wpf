using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Foreign {

    public class ForeignSMSTypeLst {
        private static List<Option> _lst = new List<Option>();

        static ForeignSMSTypeLst() {
            _lst.Add(new Option() { Key = "0", Title = Lang.txtStatusSMSOpt0 });
            _lst.Add(new Option() { Key = "1", Title = Lang.txtStatusSMSOpt1 });
            _lst.Add(new Option() { Key = "2", Title = Lang.txtStatusSMSOpt2 });
            _lst.Add(new Option() { Key = "3", Title = Lang.txtStatusSMSOpt3 });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}