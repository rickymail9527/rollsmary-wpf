using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {

    public class MDAgentJobType {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static MDAgentJobType() {

            __lst.Add(new Option() { Key = "Main", Title = Lang.txtMainJob });
            __lst.Add(new Option() { Key = "Side", Title = Lang.txtSideJob });

            __lstAll.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionAll { get { return __lstAll; } }
    }
}
