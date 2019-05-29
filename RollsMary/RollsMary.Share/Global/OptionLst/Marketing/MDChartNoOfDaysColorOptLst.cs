using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     天數 - 入場天數分佈
            41A4DD Picton Blue
            2664BF Mariner
            3F1382 Persian Indigo
            9578BA Purple Mountain's Majesty
            898989 Gray
    */

    /// <summary>
    ///  MD  Chart Color  地區 Location
    /// </summary>
    public class MDChartNoOfDaysColorOptLst {
        private static List<Option> __lstColor = new List<Option>();

        public static List<Option> OptionsColor { get { return __lstColor; } }

        static MDChartNoOfDaysColorOptLst() {
            Random rnd = new Random();
            __lstColor.Add(new Option() { Key = "1", Title = "#41A4DD", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#41A4DD")), wDescr = "41A4DD Picton Blue" });
            __lstColor.Add(new Option() { Key = "2", Title = "#2664BF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2664BF")), wDescr = "2664BF Mariner" });
            __lstColor.Add(new Option() { Key = "3", Title = "#3F1382", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3F1382")), wDescr = "3F1382 Persian Indigo" });
            __lstColor.Add(new Option() { Key = "4", Title = "#9578BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#9578BA")), wDescr = "9578BA Purple Mountain's Majesty" });
            __lstColor.Add(new Option() { Key = "5", Title = "#898989", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#898989")), wDescr = "898989 Gray" });

            for (int i = 6; i < 31; i++) {
                System.Drawing.Color _randomColor = System.Drawing.Color.FromArgb(rnd.Next(256), rnd.Next(256), rnd.Next(256));
                string _hexColor = "#" + _randomColor.R.ToString("X2") + _randomColor.G.ToString("X2") + _randomColor.B.ToString("X2");
                __lstColor.Add(new Option() { Key = i.ToString(), Title = _hexColor, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom(_hexColor)), wDescr = "Random Color" + i });
            }
        }
    }
}