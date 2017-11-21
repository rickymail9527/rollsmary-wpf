using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentIdentifyLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();
        private static List<Option> __lstColor = new List<Option>();

        static AgentIdentifyLst() {
            __lst.Add(new Option() { Key = "S", Title = Lang.global_txtShare });
            __lst.Add(new Option() { Key = "S2", Title = Lang.global_txtShareS2 });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtIsDirectCreditAcc });
            //__lst.Add(new Option() { Key = "N", Title = "AGENT" });

            __lstV2.Add(new Option() { Key = "S", Title = Lang.global_txtShare });
            __lstV2.Add(new Option() { Key = "S2", Title = Lang.global_txtShareS2 });
            __lstV2.Add(new Option() { Key = "Y", Title = Lang.txtIsDirectCreditAcc });
            //__lstV2.Add(new Option() { Key = "N", Title = Lang.wAgent });

            //Title = BG Color, Color = text Color, Descr = Text Color Code
            __lstColor.Add(new Option() { Key = "S", Title = "#fefefe", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#b9a46d")), wDescr = "#b9a46d" });
            __lstColor.Add(new Option() { Key = "S2", Title = "#d55c5c", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            __lstColor.Add(new Option() { Key = "Y", Title = "#848484", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            //__lstColor.Add(new Option() { Key = "N", Title = "AGENT", Color = new SolidColorBrush(Colors.White) });

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsV2 { get { return __lstV2; } }
        public static List<Option> ColorOptions { get { return __lstColor; } }

    }
}
