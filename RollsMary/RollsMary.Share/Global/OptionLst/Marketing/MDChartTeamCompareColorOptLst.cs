
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {

    /// <summary>
    /// MD Chart Color   
    /// </summary>
    public class MDChartTeamCompareColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        static MDChartTeamCompareColorOptLst() {
            __lstColor.Add(new Option() { Key = "Operate", Title = "#f5a623", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#f5a623")) });
            __lstColor.Add(new Option() { Key = "CNY", Title = "#f56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#f56023")) });
            __lstColor.Add(new Option() { Key = "Oversea", Title = "#00626c", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#00626c")) });
            __lstColor.Add(new Option() { Key = "Foreign", Title = "#75b231", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#75b231")) });
            __lstColor.Add(new Option() { Key = "Comp", Title = "#2ca4de", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de")) });
            __lstColor.Add(new Option() { Key = "RtnRatio", Title = "#1264c1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264c1")) });
            __lstColor.Add(new Option() { Key = "RtnIOU", Title = "#7266ba", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266ba")) });
            __lstColor.Add(new Option() { Key = "RollMuli", Title = "#ae5eb0", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ae5eb0")) });
            __lstColor.Add(new Option() { Key = "Booking", Title = "#3f1584", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3f1584")) });

        }
        public static List<Option> OptionsColor { get { return __lstColor; } }
    }
}

