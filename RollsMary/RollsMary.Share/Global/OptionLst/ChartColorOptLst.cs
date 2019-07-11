using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {
    public class ChartColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstColor2 = new List<Option>();

        static ChartColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#005b66")), wDescr = "005b66 深綠" });
            __lstColor.Add(new Option() { Key = "2", Title = "#1264C1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#01b093")), wDescr = "01b093 淺綠" });

            __lstColor2.Add(new Option() { Key = "1", Title = "#f5a623", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#f5a623")), wDescr = "f5a623 橙" });
            __lstColor2.Add(new Option() { Key = "2", Title = "#764a00", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#764a00")), wDescr = "764a00 啡" });
            __lstColor2.Add(new Option() { Key = "3", Title = "#ead909", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ead909")), wDescr = "ead909 黃" });
            __lstColor2.Add(new Option() { Key = "4", Title = "#d78b99", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#d78b99")), wDescr = "d78b99 粉紅" });
            __lstColor2.Add(new Option() { Key = "5", Title = "#b31a4b", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#b31a4b")), wDescr = "b31a4b 紫紅" });
            __lstColor2.Add(new Option() { Key = "6", Title = "#f56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#f56023")), wDescr = "f5a623 深橙" });
        }
        public static List<Option> OptionsColor { get { return __lstColor; } }
        public static List<Option> OptionsColor2 { get { return __lstColor2; } }
    }
}
