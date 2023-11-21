using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class EliteCardTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAgent = new List<Option>();

        static EliteCardTypeLst() {
            __lst.Add(new Option() { Key = "NOBILITY", Title = Lang.txtEliteNOBILITY });
            __lst.Add(new Option() { Key = "ROYALTY", Title = Lang.txtEliteROYALTY });

            __lstAgent.Add(new Option() { Key = "", Title = "---" });
            __lstAgent.Add(new Option() { Key = "ROYALTY", Title = Lang.txtEliteRoyaltyCard });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsInAgent {
            get {
                return __lstAgent;
            }
        }
    }
}