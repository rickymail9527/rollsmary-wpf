using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentStatusLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AgentStatusLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.typeStatus_A });
            __lst.Add(new Option() { Key = "I", Title = Lang.typeStatus_I });
            __lst.Add(new Option() { Key = "T", Title = Lang.typeStatus_T });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}