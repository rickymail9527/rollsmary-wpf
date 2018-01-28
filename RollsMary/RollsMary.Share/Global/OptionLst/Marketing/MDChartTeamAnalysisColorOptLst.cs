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
        private static List<Option> __lstDatingColor = new List<Option>();
        private static List<Option> __lstDiningColor = new List<Option>();

        static MDChartTeamAnalysisColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor.Add(new Option() { Key = "2", Title = "#F8E81C", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F8E81C")), wDescr = "F8E81C 鮮黃" });
            __lstColor.Add(new Option() { Key = "3", Title = "#7266BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266BA")), wDescr = "7266BA 淺紫" });
            __lstColor.Add(new Option() { Key = "4", Title = "#17B498", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#17B498")), wDescr = "17B498 淺藍綠" });
            __lstColor.Add(new Option() { Key = "5", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2CA4DE")), wDescr = "2CA4DE 淺藍" });
            __lstColor.Add(new Option() { Key = "6", Title = "#F56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F56023")), wDescr = "F56023 紅橘" });

            __lstTeamColor = __lstColor.GetRange(0, 2);
            __lstSpecialIdentityColor = __lstColor.GetRange(0, 3);

            __lstLocationColor = __lstColor;


            __lstDatingColor.Add(new Option() { Key = "1", Title = "#2ca4de", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de")), wDescr = "2ca4de " });
            __lstDatingColor.Add(new Option() { Key = "2", Title = "#1264c1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264c1")), wDescr = "1264c1 " });
            __lstDatingColor.Add(new Option() { Key = "3", Title = "#7266ba", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266ba")), wDescr = "7266ba " });
            __lstDatingColor.Add(new Option() { Key = "4", Title = "#3f1584", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3f1584")), wDescr = "3f1584 " });
            __lstDatingColor.Add(new Option() { Key = "5", Title = "#ae5eb0", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ae5eb0")), wDescr = "ae5eb0 " });
            __lstDatingColor.Add(new Option() { Key = "6", Title = "#6c117f", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#6c117f")), wDescr = "6c117f " });
            __lstDatingColor.Add(new Option() { Key = "7", Title = "#154b82", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#154b82")), wDescr = "154b82 " });
            __lstDatingColor.Add(new Option() { Key = "8", Title = "#848484", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#848484")), wDescr = "848484 " });

            __lstDiningColor.Add(new Option() { Key = "1", Title = "#2ca4de", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de")), wDescr = "2ca4de " });
            __lstDiningColor.Add(new Option() { Key = "2", Title = "#1264c1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264c1")), wDescr = "1264c1 " });
            __lstDiningColor.Add(new Option() { Key = "3", Title = "#7266ba", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266ba")), wDescr = "7266ba " });
            __lstDiningColor.Add(new Option() { Key = "4", Title = "#3f1584", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3f1584")), wDescr = "3f1584 " });
            __lstDiningColor.Add(new Option() { Key = "5", Title = "#ae5eb0", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ae5eb0")), wDescr = "ae5eb0 " });
            __lstDiningColor.Add(new Option() { Key = "6", Title = "#848484", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#848484")), wDescr = "848484 " });
        }

        public static List<Option> OptionsColor { get { return __lstColor; } }

        public static List<Option> OptionsTeamColor { get { return __lstTeamColor; } }

        public static List<Option> OptionsLocationColor { get { return __lstLocationColor; } }

        public static List<Option> OptionsSpecialIdentityColor { get { return __lstSpecialIdentityColor; } }
        public static List<Option> OptionsDatingColor { get { return __lstDatingColor; } }
        public static List<Option> OptionsDiningColor { get { return __lstDiningColor; } }
    }
}
