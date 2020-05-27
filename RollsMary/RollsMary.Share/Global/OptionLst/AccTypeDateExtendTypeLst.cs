using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AccTypeDateExtendTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AccTypeDateExtendTypeLst() {
            __lst.Add(new Option() { Key = "AGENT_TYPE", Title = Lang.txtDateExtendByAgentType });
            __lst.Add(new Option() { Key = "SELECT_MONTH", Title = Lang.txtDateExtendBySelectMonth });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                __lstAll.Add(new Option { Key = "", Title = "" });
                foreach (Option opt in __lst)
                    __lstAll.Add(opt);

                return __lstAll;
            }
        }
    }
}