using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TelebetAccountStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static TelebetAccountStatusOptLst() {
            __lst.Add(new Option() { Key = "I", Title = Lang.txtTelebetAccountStatusI });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtTelebetAccountStatusS });
            __lst.Add(new Option() { Key = "F", Title = Lang.txtTelebetAccountStatusF });

            __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
