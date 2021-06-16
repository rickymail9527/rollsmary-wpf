

using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {

    /// <summary>
    /// MD Chart Color  產品 
    /// </summary>
    public class MDChartProductColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        static MDChartProductColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#2798d0", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2798d0")), wDescr = "2798d0 Blue" });
            __lstColor.Add(new Option() { Key = "2", Title = "#1264c1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264c1")), wDescr = "75B231 Blue2" });
            __lstColor.Add(new Option() { Key = "3", Title = "#7266ba", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266ba")), wDescr = "7266ba light purple" });

        }
        public static List<Option> OptionsColor { get { return __lstColor; } }
    }
}
