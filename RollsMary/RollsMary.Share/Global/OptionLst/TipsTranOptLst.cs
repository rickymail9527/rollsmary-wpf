using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TipsTranOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __Colorlst = new List<Option>();

        static TipsTranOptLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.txtTipsTranNotDeposite });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtTipsTranDeposited });
            __lst.Add(new Option() { Key = "D", Title = Lang.txtCanceled });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.txtAll });
            __lstAll.AddRange(__lst);

            __Colorlst.Add(new Option() { Key = "O", Title = "#89BF75" });
            __Colorlst.Add(new Option() { Key = "C", Title = "#DD7D7D" });
            __Colorlst.Add(new Option() { Key = "D", Title = "#4A90E2" });

        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> Options_Color { get { return __Colorlst; } }

    }
}