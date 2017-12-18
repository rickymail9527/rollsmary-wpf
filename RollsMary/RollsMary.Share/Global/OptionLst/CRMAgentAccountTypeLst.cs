using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;


namespace RollsMary.Share.Global.OptionLst {
    public class CRMAgentAccountTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstColor = new List<Option>();


        static CRMAgentAccountTypeLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.global_txtAgentAccountType1Desc, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#C3CCD4")) });
            __lst.Add(new Option() { Key = "2", Title = Lang.global_txtAgentAccountType2, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#55b85d")) });
            __lst.Add(new Option() { Key = "3", Title = Lang.global_txtAgentAccountType3, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#39d1db")) });
            __lst.Add(new Option() { Key = "4", Title = Lang.global_txtAgentAccountType4, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#f460b5")) });
            __lst.Add(new Option() { Key = "5", Title = Lang.global_txtAgentAccountType5, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#e6b856")) });
            __lst.Add(new Option() { Key = "6", Title = Lang.global_txtAgentAccountType6, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#d55c5c")) });
            __lst.Add(new Option() { Key = "7", Title = Lang.global_txtAgentAccountType7, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")) });

            //Title = Background Color, Color = Text Color, wDescr = Text Color Code
            __lstColor.Add(new Option() { Key = "1", Title = "#C3CCD4", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            __lstColor.Add(new Option() { Key = "2", Title = "#55b85d", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            __lstColor.Add(new Option() { Key = "3", Title = "#39d1db", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            __lstColor.Add(new Option() { Key = "4", Title = "#f460b5", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            __lstColor.Add(new Option() { Key = "5", Title = "#e6b856", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            __lstColor.Add(new Option() { Key = "6", Title = "#d55c5c", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#fefefe")), wDescr = "#fefefe" });
            __lstColor.Add(new Option() { Key = "7", Title = "#fefefe", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#b9a46d")), wDescr = "#b9a46d" });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsColor { get { return __lstColor; } }
    }
}
