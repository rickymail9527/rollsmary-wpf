using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {
    public class IISTypeOptLst {
        private static List<Option> __lstForLight = new List<Option>();
        private static List<Option> __lst = new List<Option>();

        static IISTypeOptLst() {
            __lstForLight.Add(new Option() { Key = "Y", Title = Lang.txtSiteSignalRConnected + System.Environment.NewLine + System.Environment.NewLine + Lang.txtSiteSignalRColorDesc, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FF2DBB03")) });
            __lstForLight.Add(new Option() { Key = "-", Title = Lang.txtSiteSignalROASyncFailed + System.Environment.NewLine + System.Environment.NewLine + Lang.txtSiteSignalRColorDesc, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFD700")) });
            __lstForLight.Add(new Option() { Key = "N", Title = Lang.txtSiteSignalRDisconnected + System.Environment.NewLine + System.Environment.NewLine + Lang.txtSiteSignalRColorDesc, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFF0000")) });

            __lst.Add(new Option() { Key = "Y", Title = Lang.txtOfflineConnected, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FF2DBB03")) });
            __lst.Add(new Option() { Key = "-", Title = Lang.txtOfflineOASyncFailed, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFD700")) });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtOfflineDisconnected, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFF0000")) });
        }

        public static List<Option> OptionsForLight {
            get { return __lstForLight; }
        }

        public static List<Option> Options {
            get { return __lst; }
        }
    }
}
