
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     接觸 Contact
        838383 灰
        F56023 紅橘
        B41A4B 暗紅
        F5A623 橘黃
        D78B99 粉紅
        EAD909 檸檬黃
        764A00 棕啡
         */
    /// <summary>
    /// MD  Chart Color  接觸 Contact
    /// </summary>
    public class MDChartContactColorOptLst {
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstContactTypeColor = new List<Option>();
        private static List<Option> __lstComplaintColor = new List<Option>();
        private static List<Option> __lstReturnMCommSetColor = new List<Option>();
        private static List<Option> __lstReturnMCommSetColor_CurrentMonth = new List<Option>();


        static MDChartContactColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#838383", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#838383")), wDescr = "838383 灰" });
            __lstColor.Add(new Option() { Key = "2", Title = "#F56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F56023")), wDescr = "F56023 紅橘" });
            __lstColor.Add(new Option() { Key = "3", Title = "#B41A4B", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#B41A4B")), wDescr = "B41A4B 暗紅" });
            __lstColor.Add(new Option() { Key = "4", Title = "#F5A623", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F5A623")), wDescr = "F5A623 橘黃" });
            __lstColor.Add(new Option() { Key = "5", Title = "#D78B99", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#D78B99")), wDescr = "D78B99 粉紅" });
            __lstColor.Add(new Option() { Key = "6", Title = "#EAD909", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#EAD909")), wDescr = "EAD909 檸檬黃" });
            __lstColor.Add(new Option() { Key = "7", Title = "#764A00", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#764A00")), wDescr = "764A00 棕啡" });
            __lstColor.Add(new Option() { Key = "8", Title = "#165f63", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#165f63")), wDescr = "165f63 Dark Green 深綠" });

            __lstColor.Add(new Option() { Key = "9", Title = "#347BCC", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#347BCC")), wDescr = "347BCC 藍" });
            __lstColor.Add(new Option() { Key = "10", Title = "#17B498", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#17B498")), wDescr = "17B498 綠" });

            __lstContactTypeColor.Add(__lstColor[0]);
            __lstContactTypeColor.Add(__lstColor[3]);

            __lstComplaintColor.Add(__lstColor[1]);
            __lstComplaintColor.Add(__lstColor[3]);

            __lstReturnMCommSetColor.Add(__lstColor[8]);
            __lstReturnMCommSetColor.Add(__lstColor[9]);
            __lstReturnMCommSetColor.Add(__lstColor[0]);

            __lstReturnMCommSetColor_CurrentMonth.Add(__lstColor[9]);


        }
        public static List<Option> OptionsColor { get { return __lstColor; } }
        public static List<Option> OptionsContactTypeColor { get { return __lstContactTypeColor; } }
        public static List<Option> OptionsComplaintColor { get { return __lstComplaintColor; } }

        public static List<Option> OptionsReturnMCommSetColor { get { return __lstReturnMCommSetColor; } }

        public static List<Option> OptionsReturnMCommSetColor_CurrentMonth { get { return __lstReturnMCommSetColor_CurrentMonth; } }


    }
}
