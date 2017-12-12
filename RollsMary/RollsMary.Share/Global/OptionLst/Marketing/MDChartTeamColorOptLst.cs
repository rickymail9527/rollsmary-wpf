using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     組別比較 Team
        F56023 紅橘
        EAD909 檸檬黃
         */
    /// <summary>
    /// MD  Chart Color 組別比較 Team
    /// </summary>
    public class MDChartTeamColorOptLst {
        private static List<Option> __lstColor = new List<Option>();

        static MDChartTeamColorOptLst() {
            __lstColor.Add(new Option() { Key = "2", Title = "#F56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F56023")), wDescr = "F56023 紅橘" });
            __lstColor.Add(new Option() { Key = "6", Title = "#EAD909", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#EAD909")), wDescr = "EAD909 檸檬黃" });
        }

        public static List<Option> OptionsColor { get { return __lstColor; } }
    }
}
