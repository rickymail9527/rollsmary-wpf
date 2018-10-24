
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     入場 PlaceIn
        838383 灰
        75B231 淺青綠
        18661F 深綠
        EAD909 檸檬黃
         */
    /// <summary>
    /// MD Chart Color  入場 PlaceIn
    /// </summary>
    public class MDChartPlaceInColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstColor2 = new List<Option>();
        private static List<Option> __lstColor3 = new List<Option>();
        private static List<Option> __lstColor4 = new List<Option>();

        static MDChartPlaceInColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor.Add(new Option() { Key = "2", Title = "#75B231", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#75B231")), wDescr = "75B231 淺青綠" });
            __lstColor.Add(new Option() { Key = "3", Title = "#18661F", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#18661F")), wDescr = "18661F 深綠" });
            __lstColor.Add(new Option() { Key = "4", Title = "#EAD909", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#EAD909")), wDescr = "EAD909 檸檬黃" });

            __lstColor2.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor2.Add(new Option() { Key = "2", Title = "#75B231", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#75B231")), wDescr = "75B231 淺青綠" });

            __lstColor3.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor3.Add(new Option() { Key = "2", Title = "#18661F", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#18661F")), wDescr = "18661F 深綠" });

            __lstColor4.Add(new Option() { Key = "1", Title = "#75B231", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#75B231")), wDescr = "75B231 淺青綠" });
            __lstColor4.Add(new Option() { Key = "2", Title = "#18661F", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#18661F")), wDescr = "18661F 深綠" });

        }
        public static List<Option> OptionsColor { get { return __lstColor; } }

        public static List<Option> OptionsColor2 { get { return __lstColor2; } }

        public static List<Option> OptionsColor3 { get { return __lstColor3; } }

        public static List<Option> OptionsColor4 { get { return __lstColor4; } }
    }
}
