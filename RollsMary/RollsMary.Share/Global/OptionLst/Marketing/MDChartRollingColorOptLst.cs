
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     轉碼/輸贏排名 Rolling
        838383 灰
        F8E81C 鮮黃
        7266BA 淺紫
        17B498 淺藍綠
        2CA4DE 淺藍
        F56023 紅橘
         */
    /// <summary>
    /// MD Chart Color 轉碼Rolling
    /// </summary>
    public class MDChartRollingColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstColorFilter_Rolling = new List<Option>();
        private static List<Option> __lstColorFilter_WL = new List<Option>();
        static MDChartRollingColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor.Add(new Option() { Key = "2", Title = "#F8E81C", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F8E81C")), wDescr = "F8E81C 鮮黃" });
            __lstColor.Add(new Option() { Key = "3", Title = "#7266BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266BA")), wDescr = "7266BA 淺紫" });
            __lstColor.Add(new Option() { Key = "4", Title = "#17B498", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#17B498")), wDescr = "17B498 淺藍綠" });
            __lstColor.Add(new Option() { Key = "5", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2CA4DE")), wDescr = "2CA4DE 淺藍" });
            __lstColor.Add(new Option() { Key = "6", Title = "#F56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F56023")), wDescr = "F56023 紅橘" });


            __lstColorFilter_Rolling.Add(new Option() { Key = "1", Title = "#F8E81C", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F8E81C")), wDescr = "F8E81C 鮮黃" });
            __lstColorFilter_Rolling.Add(new Option() { Key = "2", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2CA4DE")), wDescr = "2CA4DE 淺藍" });
            __lstColorFilter_Rolling.Add(new Option() { Key = "3", Title = "#7266BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266BA")), wDescr = "7266BA 淺紫" });
            for (int i = 4; i < 11; i++) {
                __lstColorFilter_Rolling.Add(new Option() { Key = i.ToString(), Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            }

            __lstColorFilter_WL.Add(new Option() { Key = "1", Title = "#13B699", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#13B699")), wDescr = "13B699 綠" });
            __lstColorFilter_WL.Add(new Option() { Key = "2", Title = "#F66021", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F66021")), wDescr = "F66021 橙" });


        }
        public static List<Option> OptionsColor { get { return __lstColor; } }
        public static List<Option> OptionsColorFilter_Rolling { get { return __lstColorFilter_Rolling; } }
        public static List<Option> OptionsColorFilter_WL { get { return __lstColorFilter_WL; } }
    }
}
