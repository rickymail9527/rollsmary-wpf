using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class SpecApproveTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static SpecApproveTypeOptLst() {
            __lst.Add(new Option() { Key = "INTERNAL_CONDITION", Title = Lang.txtSpecApproveType_IC });
            __lst.Add(new Option() { Key = "HUAGE_APPROVA", Title = Lang.txtSpecApproveType_HA });
            __lst.Add(new Option() { Key = "SYS_FIX", Title = Lang.txtSpecApproveType_SF });
            __lst.Add(new Option() { Key = "TRY_LEVE", Title = Lang.txtSpecApproveType_TL });
            __lst.Add(new Option() { Key = "DN_SYS_FIX", Title = Lang.txtSpecApproveType_DSF });
            __lst.Add(new Option() { Key = "DN_INTERNAL_REQ", Title = Lang.txtSpecApproveType_DIR });

            __lstAll.Add(new Option { Key = "", Title = Lang.All });
            foreach (Option opt in __lst)
                __lstAll.Add(opt);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
