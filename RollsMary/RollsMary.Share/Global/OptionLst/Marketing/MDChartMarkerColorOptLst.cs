
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*     
    借貸 Marker
        838383 灰
        00626C 深藍綠
        17B498 淺藍綠
        1264C1 深藍
        2CA4DE 淺藍
         */
    /// <summary>
    ///MD  Chart Color  借貸 Marker
    /// </summary>
    public class MDChartMarkerColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstBarColor = new List<Option>();
        static MDChartMarkerColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor.Add(new Option() { Key = "2", Title = "#00626C", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#00626C")), wDescr = "00626C 深藍綠" });
            __lstColor.Add(new Option() { Key = "3", Title = "#17B498", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#17B498")), wDescr = "17B498 淺藍綠" });
            __lstColor.Add(new Option() { Key = "4", Title = "#1264C1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264C1")), wDescr = "1264C1 深藍" });
            __lstColor.Add(new Option() { Key = "5", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2CA4DE")), wDescr = "2CA4DE 淺藍" });

            __lstBarColor.Add(__lstColor[1]);
            __lstBarColor.Add(__lstColor[2]);

           

        }
        public static List<Option> OptionsColor { get { return __lstColor; } }

        public static List<Option> OptionsBarColor { get { return __lstBarColor; } }
    }
}
