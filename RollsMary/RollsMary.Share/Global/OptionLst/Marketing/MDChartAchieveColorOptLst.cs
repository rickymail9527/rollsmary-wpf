
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     業績 Achieve
        2CA4DE 淺藍
        1264C1 深藍
        7266BA 淺紫
        3F1584 深紫
        AE5EB0 淺粉紫
        6C117F 深紅紫
    */
    /// <summary>
    ///  MD  Chart Color  業績 Achieve
    /// </summary>
    public class MDChartAchieveColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lst2Color = new List<Option>();
        private static List<Option> __lst3Color = new List<Option>();

        static MDChartAchieveColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2CA4DE")), wDescr = "2CA4DE 淺藍" });
            __lstColor.Add(new Option() { Key = "2", Title = "#1264C1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264C1")), wDescr = "1264C1 深藍" });
            __lstColor.Add(new Option() { Key = "3", Title = "#7266BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266BA")), wDescr = "7266BA 淺紫" });
            __lstColor.Add(new Option() { Key = "4", Title = "#3F1584", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3F1584")), wDescr = "3F1584 深紫" });
            __lstColor.Add(new Option() { Key = "5", Title = "#AE5EB0", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#AE5EB0")), wDescr = "AE5EB0 淺粉紫" });
            __lstColor.Add(new Option() { Key = "6", Title = "#6C117F", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#6C117F")), wDescr = "6C117F 深紅紫" });

            __lst2Color.Add(__lstColor[1]);
            __lst2Color.Add(__lstColor[2]);
            __lst2Color.Add(__lstColor[0]);
            __lst2Color.Add(__lstColor[3]);
            __lst2Color.Add(__lstColor[4]);
            __lst2Color.Add(__lstColor[5]);

            __lst3Color.Add(__lstColor[2]);
            __lst3Color.Add(__lstColor[3]);
            __lst3Color.Add(__lstColor[4]);
            __lst3Color.Add(__lstColor[0]);
            __lst3Color.Add(__lstColor[1]);
            __lst3Color.Add(__lstColor[5]);


        }
        public static List<Option> OptionsColor { get { return __lstColor; } }

        public static List<Option> OptionsColor2 { get { return __lst2Color; } }

        public static List<Option> OptionsColor3 { get { return __lst3Color; } }
    }
}
