using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     組別比較 Team
        838383 灰
        F8E81C 鮮黃
        7266BA 淺紫
        17B498 淺藍綠
        2CA4DE 淺藍
        F56023 紅橘
         */
    /// <summary>
    /// MD  Chart Color 組別比較 Team
    /// </summary>
    public class MDChartTeamAnalysisColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstTeamColor = new List<Option>();
        private static List<Option> __lstLocationColor = new List<Option>();
        private static List<Option> __lstSpecialIdentityColor = new List<Option>();

        static MDChartTeamAnalysisColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor.Add(new Option() { Key = "2", Title = "#F8E81C", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F8E81C")), wDescr = "F8E81C 鮮黃" });
            __lstColor.Add(new Option() { Key = "3", Title = "#7266BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266BA")), wDescr = "7266BA 淺紫" });
            __lstColor.Add(new Option() { Key = "4", Title = "#17B498", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#17B498")), wDescr = "17B498 淺藍綠" });
            __lstColor.Add(new Option() { Key = "5", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2CA4DE")), wDescr = "2CA4DE 淺藍" });
            __lstColor.Add(new Option() { Key = "6", Title = "#F56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F56023")), wDescr = "F56023 紅橘" });
            __lstColor.Add(new Option() { Key = "7", Title = "#A56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#A56023")), wDescr = "" });
            __lstColor.Add(new Option() { Key = "8", Title = "#F5F023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F5F023")), wDescr = "" });

            __lstTeamColor = __lstColor.GetRange(0, 2);
            __lstSpecialIdentityColor = __lstColor.GetRange(0, 3);

            __lstLocationColor = __lstColor;
        }

        public static List<Option> OptionsColor { get { return __lstColor; } }

        public static List<Option> OptionsTeamColor { get { return __lstTeamColor; } }

        public static List<Option> OptionsLocationColor { get { return __lstLocationColor; } }

        public static List<Option> OptionsSpecialIdentityColor { get { return __lstSpecialIdentityColor; } }
    }
}
