using System.Collections.Generic;
using System.Windows.Media;
using RollsMary.Share.Models;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMCashTransferRefundStatusLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __Colorlst = new List<Option>();

        static CRMCashTransferRefundStatusLst() {
            __lst.Add(new Option() { Key = "P", Title = RollsMary.Share.Resources.Lang.typeStatusRequest_NotProcess });
            __lst.Add(new Option() { Key = "A", Title = RollsMary.Share.Resources.Lang.typeStatusRequest_InProcess });
            __lst.Add(new Option() { Key = "C", Title = RollsMary.Share.Resources.Lang.typeStatusRequest_Complete });
            __lst.Add(new Option() { Key = "T", Title = RollsMary.Share.Resources.Lang.typeStatusRequest_Cancel });

            __Colorlst.Add(new Option() { Key = "P", Title = "#E59393", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "A", Title = "#FFCF61", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "C", Title = "#55B85D", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "T", Title = "#9B9B9B", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_Color { get { return __Colorlst; } }
    }
}
