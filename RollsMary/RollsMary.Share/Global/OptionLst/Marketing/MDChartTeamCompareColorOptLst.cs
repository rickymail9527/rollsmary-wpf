
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {

    /// <summary>
    /// MD Chart Color   
    /// </summary>
    public class MDChartTeamCompareColorOptLst {
        private static List<Option> __lstColorOperate = new List<Option>();
        private static List<Option> __lstColorCNY = new List<Option>();
        private static List<Option> __lstColorOversea = new List<Option>();
        private static List<Option> __lstColorForeign = new List<Option>();
        private static List<Option> __lstColorComp = new List<Option>();
        private static List<Option> __lstColorRtnRatio = new List<Option>();
        private static List<Option> __lstColorRtnIOU = new List<Option>();
        private static List<Option> __lstColorRollMuli = new List<Option>();
        private static List<Option> __lstColorBooking = new List<Option>();
        private static List<Option> __lstColorOther1 = new List<Option>();
        private static List<Option> __lstColorOther2 = new List<Option>();
        private static List<Option> __lstColorOther3 = new List<Option>();

        static MDChartTeamCompareColorOptLst() {
            __lstColorOperate.Add(new Option() { Key = "1", Title = "#f5a623", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#f5a623")), wDescr = "Operate" });
            __lstColorCNY.Add(new Option() { Key = "1", Title = "#f56023", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#f56023")), wDescr = "CNY" });
            __lstColorOversea.Add(new Option() { Key = "1", Title = "#00626c", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#00626c")), wDescr = "Oversea" });
            __lstColorForeign.Add(new Option() { Key = "1", Title = "#75b231", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#75b231")), wDescr = "Foreign" });
            __lstColorComp.Add(new Option() { Key = "1", Title = "#2ca4de", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de")), wDescr = "Comp" });
            __lstColorRtnRatio.Add(new Option() { Key = "1", Title = "#1264c1", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#1264c1")), wDescr = "RtnRatio" });
            __lstColorRtnIOU.Add(new Option() { Key = "1", Title = "#7266ba", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#7266ba")), wDescr = "RtnIOU" });
            __lstColorRollMuli.Add(new Option() { Key = "1", Title = "#ae5eb0", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#ae5eb0")), wDescr = "RollMuli" });
            __lstColorBooking.Add(new Option() { Key = "1", Title = "#3f1584", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3f1584")), wDescr = "Booking" });

            __lstColorOther1.Add(new Option() { Key = "1", Title = "#b71016", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#b71016")), wDescr = "" });
            __lstColorOther2.Add(new Option() { Key = "1", Title = "#120fb7", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#120fb7")), wDescr = "" });
            __lstColorOther3.Add(new Option() { Key = "1", Title = "#0fb747", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#0fb747")), wDescr = "" });

        }
        public static List<Option> OperateOptionsColor { get { return __lstColorOperate; } }
        public static List<Option> CNYOptionsColor { get { return __lstColorCNY; } }
        public static List<Option> OverseaOptionsColor { get { return __lstColorOversea; } }
        public static List<Option> ForeignOptionsColor { get { return __lstColorForeign; } }
        public static List<Option> CompOptionsColor { get { return __lstColorComp; } }
        public static List<Option> RtnRatioOptionsColor { get { return __lstColorRtnRatio; } }
        public static List<Option> RtnIOUOptionsColor { get { return __lstColorRtnIOU; } }
        public static List<Option> RollMuliOptionsColor { get { return __lstColorRollMuli; } }
        public static List<Option> BookingOptionsColor { get { return __lstColorBooking; } }
        public static List<Option> Other1OptionsColor { get { return __lstColorOther1; } }
        public static List<Option> Other2OptionsColor { get { return __lstColorOther2; } }
        public static List<Option> Other3OptionsColor { get { return __lstColorOther3; } }

    }
}

