using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     地區 - 本月開工地區分佈
            41A4DD Picton Blue
            2664BF Mariner
            3F1382 Persian Indigo
            9578BA Purple Mountain's Majesty
            898989 Gray
    */

    /*
     地區 - 開工概況
            898989 Gray
            9578BA Purple Mountain's Majesty
    */

    /// <summary>
    ///  MD  Chart Color  地區 Location
    /// </summary>
    public class MDChartLocationColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lst2Color = new List<Option>();

        public static List<Option> OptionsColor { get { return __lstColor; } }

        public static List<Option> OptionsColor2 { get { return __lst2Color; } }

        static MDChartLocationColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#41A4DD", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#41A4DD")), wDescr = "41A4DD Picton Blue" });
            __lstColor.Add(new Option() { Key = "2", Title = "#2664BF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2664BF")), wDescr = "2664BF Mariner" });
            __lstColor.Add(new Option() { Key = "3", Title = "#3F1382", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3F1382")), wDescr = "3F1382 Persian Indigo" });
            __lstColor.Add(new Option() { Key = "4", Title = "#9578BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#9578BA")), wDescr = "9578BA Purple Mountain's Majesty" });
            __lstColor.Add(new Option() { Key = "5", Title = "#898989", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#898989")), wDescr = "898989 Gray" });

            __lst2Color.Add(__lstColor[0]);
            __lst2Color.Add(__lstColor[4]);
        }
    }
}