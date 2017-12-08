using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     戶口結構 Account Structure
        4C98AF Hippie Blue        
        4B73A6 San Marino        
        95A9CF Polo Blue
        70588E Butterfly Bush
        D68440 Raw Sienna
        A64544 Apple Blossom
        8AA552 Chelsea Cucumber
    */

    /*
     戶口結構 (總結) Account Structure Summary
        4C98AF Hippie Blue        
        4B73A6 San Marino        
        95A9CF Polo Blue
    */

    /// <summary>
    ///  MD  Chart Color  戶口結構 Account Structure
    /// </summary>
    public class MDChartAccountStructureColorOptLst {
        private static List<Option> __lst2Color = new List<Option>();
        private static List<Option> __lst3Color = new List<Option>();
        private static List<Option> __lstColor = new List<Option>();

        public static List<Option> OptionsColor { get { return __lstColor; } }

        public static List<Option> OptionsSummaryColor { get { return __lst2Color; } }

        public static List<Option> OptionsColor2 { get { return __lst3Color; } }

        static MDChartAccountStructureColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#4C98AF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#4C98AF")), wDescr = "4C98AF Hippie Blue" });
            __lstColor.Add(new Option() { Key = "2", Title = "#4B73A6", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#4B73A6")), wDescr = "4B73A6 San Marino" });
            __lstColor.Add(new Option() { Key = "3", Title = "#95A9CF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#95A9CF")), wDescr = "95A9CF Polo Blue" });
            __lstColor.Add(new Option() { Key = "4", Title = "#70588E", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#70588E")), wDescr = "70588E Butterfly Bush" });
            __lstColor.Add(new Option() { Key = "5", Title = "#D68440", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#D68440")), wDescr = "D68440 Raw Sienna" });
            __lstColor.Add(new Option() { Key = "6", Title = "#A64544", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#A64544")), wDescr = "A64544 Apple Blossom" });
            __lstColor.Add(new Option() { Key = "7", Title = "#8AA552", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#8AA552")), wDescr = "8AA552 Chelsea Cucumber" });

            __lst2Color = __lstColor.GetRange(0, 3);

            __lst3Color.Add(__lstColor[0]);
            __lst3Color.Add(__lstColor[4]);
        }
    }
}