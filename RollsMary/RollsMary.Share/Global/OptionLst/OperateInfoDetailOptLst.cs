using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class OperateInfoDetailOptLst {
        private static List<Option> __lst = new List<Option>();

        static OperateInfoDetailOptLst() {
            __lst.Add(new Option() { Key = "0", Title = Lang.All });
            __lst.Add(new Option() { Key = "1", Title = Lang.lblMainIntroduce });
            __lst.Add(new Option() { Key = "2", Title = Lang.lblOthersIntroduce });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}