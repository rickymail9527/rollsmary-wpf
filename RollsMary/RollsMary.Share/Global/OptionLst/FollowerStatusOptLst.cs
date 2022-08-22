using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class FollowerStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __gamelst = new List<Option>();

        static FollowerStatusOptLst() {
            __lst.Add(new Option() { Key = null, Title = "", Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst.Add(new Option() { Key = "O", Title = Lang.btnApprove, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst.Add(new Option() { Key = "S", Title = Lang.btnApprove, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst.Add(new Option() { Key = "C", Title = Lang.action_FOLLOWEND_type, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst.Add(new Option() { Key = "F", Title = Lang.action_FOLLOWEND_type, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst.Add(new Option() { Key = "R", Title = Lang.btnReject, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

            __gamelst.Add(new Option() { Key = "OPERATE", Title = Lang.txtOperating });
            __gamelst.Add(new Option() { Key = "PLACE", Title = Lang.global_txtPlace });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> GameOptions { get { return __gamelst; } }
    }
}