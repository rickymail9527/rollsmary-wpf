using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {


    /// <summary>
    ///  MD  Chart Color
    /// </summary>
    public class MDCharIOURtnRatioColorOptLst {
        private static List<Option> __lstColor = new List<Option>();

        public static List<Option> OptionsColor { get { return __lstColor; } }



        static MDCharIOURtnRatioColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#2ca4de", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de")) });
            __lstColor.Add(new Option() { Key = "2", Title = "#601986", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#601986")) });
            __lstColor.Add(new Option() { Key = "3", Title = "#3F1382", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3F1382")) });
            __lstColor.Add(new Option() { Key = "4", Title = "#7266ba", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266ba")) });
            __lstColor.Add(new Option() { Key = "5", Title = "#1264c1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264c1")) });


        }
    }
}