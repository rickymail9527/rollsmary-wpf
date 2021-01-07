
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollingIncludeProgramOptLst {
        private static List<Option> __lst = new List<Option>();

        static RollingIncludeProgramOptLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.txtNotIncludeProgramRolling });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtIncludeProgramRolling });
            __lst.Add(new Option() { Key = "O", Title = Lang.txtOnlyIncludeProgramRolling });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
