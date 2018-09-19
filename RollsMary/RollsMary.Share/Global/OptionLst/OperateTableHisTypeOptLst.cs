using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class OperateTableHisTypeOptLst {
        private static List<Option> _lst = new List<Option>();

        static OperateTableHisTypeOptLst() {
            _lst.Add(new Option() { Key = "I", Title = Lang.txtOperateTableHisTypeIn });
            _lst.Add(new Option() { Key = "O", Title = Lang.txtOperateTableHisTypeOut });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
