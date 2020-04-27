using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;


namespace RollsMary.Share.Global.OptionLst {
    public class CRMAgentAccountTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstColor = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lstAllColor = new List<Option>();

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

            __lstAll.Add(new Option() { Key = "N01", Title = Lang.global_txtAgentAccountType_N01, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "G01", Title = Lang.global_txtAgentAccountType_G01, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "G02", Title = Lang.global_txtAgentAccountType_G02, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "G03", Title = Lang.global_txtAgentAccountType_G03, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "G04", Title = Lang.global_txtAgentAccountType_G04, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "G05", Title = Lang.global_txtAgentAccountType_G05, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "G06", Title = Lang.global_txtAgentAccountType_G06, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")) });

            __lstAll.Add(new Option() { Key = "A01", Title = Lang.global_txtAgentAccountType_A01, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "A02", Title = Lang.global_txtAgentAccountType_A02, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "A03", Title = Lang.global_txtAgentAccountType_A03, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __lstAll.Add(new Option() { Key = "A04", Title = Lang.global_txtAgentAccountType_A04, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")) });

            __lstAll.Add(new Option() { Key = "S01", Title = Lang.global_txtAgentAccountType_S01, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")) });
            __lstAll.Add(new Option() { Key = "S02", Title = Lang.global_txtAgentAccountType_S02, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")) });

            __lstAllColor.Add(new Option() { Key = "N01", Title = "#C2DEFF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "G01", Title = "#A84BFF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "G02", Title = "#FFE798", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "G03", Title = "#FFC500", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "G04", Title = "#EEEEEE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "G05", Title = "#B2B2B2", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "G06", Title = "#000000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")), wDescr = "#FFFFFF" });

            __lstAllColor.Add(new Option() { Key = "A01", Title = "#FF0000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "A02", Title = "#FFC500", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "A03", Title = "#B2B2B2", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")), wDescr = "#000000" });
            __lstAllColor.Add(new Option() { Key = "A04", Title = "#000000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")), wDescr = "#FFFFFF" });

            __lstAllColor.Add(new Option() { Key = "S01", Title = "#004BA5", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")), wDescr = "#FFFFFF" });
            __lstAllColor.Add(new Option() { Key = "S02", Title = "#000000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ffffff")), wDescr = "#FFFFFF" });


            __lstAll.AddRange(__lst);
            __lstAllColor.AddRange(__lstColor);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsColor { get { return __lstColor; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
        public static List<Option> OptionsAllColor { get { return __lstAllColor; } }
    }
}
