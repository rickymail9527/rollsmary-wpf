
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     批額分佈 
    */

    /// <summary>
    ///  MD  Chart Color  地區 Location
    /// </summary>
    public class MDChartCreditColorOptLst {
        private static List<Option> __lstColor = new List<Option>();


        public static List<Option> OptionsColor { get { return __lstColor; } }


        static MDChartCreditColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#898989", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#898989")), wDescr = "898989 Gray" });
            __lstColor.Add(new Option() { Key = "2", Title = "#377dce", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#377dce")), wDescr = "377dce Blue" });
            __lstColor.Add(new Option() { Key = "3", Title = "#2ca4de", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de")), wDescr = "2ca4de Blue2" });



        }
    }
}