using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {
    public class UCCRMBarAgentPreferenceColorOptLst {
        private static List<Option> __lstColor = new List<Option>();

        static UCCRMBarAgentPreferenceColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#EF5EB3", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#EF5EB3")), wDescr = "Brilliant Rose" });
            __lstColor.Add(new Option() { Key = "1", Title = "#EF5EB3", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#E2B85B")), wDescr = "Equator" });
            __lstColor.Add(new Option() { Key = "1", Title = "#EF5EB3", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#D05B5C")), wDescr = "Chestnut Rose" });
            __lstColor.Add(new Option() { Key = "1", Title = "#EF5EB3", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#5DB861")), wDescr = "Fern" });
            __lstColor.Add(new Option() { Key = "1", Title = "#EF5EB3", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#50D1DB")), wDescr = "Viking" });
            __lstColor.Add(new Option() { Key = "1", Title = "#EF5EB3", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#E19393")), wDescr = "Petite Orchid" });
        }

        public static List<Option> OptionsColor { get { return __lstColor; } }
    }
}
