using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class PlayTypeCodeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lstAll_BPlay = new List<Option>();

        static PlayTypeCodeLst() {
            __lst = Func.Get_ValueSource("PLAYTYPE", false);

            __lstAll.Add(new Option() { Key = "", Title = Lang.global_txtEmptyString });
            __lstAll.AddRange(__lst);

            __lstAll_BPlay.Add(new Option() { Key = "ALL", Title = Lang.txtAll });
            __lstAll_BPlay.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
        public static List<Option> OptionsAll_BPlay { get { return __lstAll_BPlay; } }
    }
}