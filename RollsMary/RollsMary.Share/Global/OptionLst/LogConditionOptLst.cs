using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class LogConditionOptLst {
        private static List<Option> __lst = new List<Option>();

        static LogConditionOptLst() {
            __lst.Add(new Option() { Key = "IDNO", Title = Lang.global_txtIDNo });
            __lst.Add(new Option() { Key = "NAME", Title = Lang.global_txtName });
            __lst.Add(new Option() { Key = "NAME_IDNO", Title = Lang.txtNAME_IDNO });
            __lst.Add(new Option() { Key = "NAME_BIRTHDATE", Title = Lang.txtNAME_BIRD });
            __lst.Add(new Option() { Key = "NAME_IDNO_BIRTHDATE", Title = Lang.txtNAME_IDNO_BIRD });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
