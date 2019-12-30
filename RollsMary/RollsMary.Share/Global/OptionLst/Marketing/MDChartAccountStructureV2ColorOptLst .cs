using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    /*
     戶口結構 - 有效 Account Structure Active
            41A4DD Picton Blue
            2664BF Mariner
            C2C2C2 Silver
            898989 Gray
            9578BA Purple Mountain's Majesty
    */

    /*
     戶口結構 - 不活躍  Account Structure Inactive
            898989 Gray
            9578BA Purple Mountain's Majesty
    */

    /*
     戶口結構 (總結) Account Structure Summary
        41A4DD Picton Blue        
        2D3C64 Rhino        
        898989 Gray
    */

    /// <summary>
    ///  MD  Chart Color  戶口結構 Account Structure
    /// </summary>
    public class MDChartAccountStructureV2ColorOptLst {
        private static List<Option> __lst2Color = new List<Option>();
        private static List<Option> __lst3Color = new List<Option>();
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstFinishUnFinishColor = new List<Option>();

        public static List<Option> OptionsActiveColor { get { return __lstColor; } }

        public static List<Option> OptionsSummaryColor { get { return __lst2Color; } }

        public static List<Option> OptionsInActiveColor { get { return __lst3Color; } }

        public static List<Option> OptionFinishUnFinish { get { return __lstFinishUnFinishColor;  } }

        static MDChartAccountStructureV2ColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#41A4DD", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#41A4DD")), wDescr = "41A4DD Picton Blue" });
            __lstColor.Add(new Option() { Key = "2", Title = "#2664BF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2664BF")), wDescr = "2664BF Mariner" });
            __lstColor.Add(new Option() { Key = "3", Title = "#C2C2C2", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#C2C2C2")), wDescr = "C2C2C2 Silver" });
            __lstColor.Add(new Option() { Key = "4", Title = "#898989", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#898989")), wDescr = "898989 Gray" });
            __lstColor.Add(new Option() { Key = "5", Title = "#9578BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#9578BA")), wDescr = "9578BA Purple Mountain's Majesty" });

            __lst2Color.Add(new Option() { Key = "1", Title = "#41A4DD", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#41A4DD")), wDescr = "41A4DD Picton Blue" });
            __lst2Color.Add(new Option() { Key = "2", Title = "#2D3C64", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2D3C64")), wDescr = "2D3C64 Rhino" });
            __lst2Color.Add(new Option() { Key = "3", Title = "#898989", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#898989")), wDescr = "898989 Gray" });

            __lst3Color.Add(new Option() { Key = "1", Title = "#898989", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#898989")), wDescr = "898989 Gray" });
            __lst3Color.Add(new Option() { Key = "2", Title = "#9578BA", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#9578BA")), wDescr = "9578BA Purple Mountain's Majesty" });

            __lstFinishUnFinishColor.Add(new Option() { Key = "1", Title = "#2CA4DE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2CA4DE")), wDescr = "#2CA4DE Blue" });
            __lstFinishUnFinishColor.Add(new Option() { Key = "2", Title = "#7E7E7E", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7E7E7E")), wDescr = "#7E7E7E Gray" });

        }
    }
}