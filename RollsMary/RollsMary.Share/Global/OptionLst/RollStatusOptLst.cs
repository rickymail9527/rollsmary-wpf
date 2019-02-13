using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class RollStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lst_Roll = new List<Option>();
        private static List<Option> __lst_Status_Place = new List<Option>();
        private static List<Option> __lst_Status_Pit = new List<Option>();

        static RollStatusOptLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.txtRollStatusOptO, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtRollStatusOptC, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);

            __lst_Status_Place.Add(new Option() { Key = null, Title = "", Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst_Status_Place.Add(new Option() { Key = "O", Title = Lang.txtRollStatusOptO, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst_Status_Place.Add(new Option() { Key = "C", Title = Lang.txtRollStatusOptC, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

            __lst_Roll.Add(new Option() { Key = "O", Title = Lang.txtCheckIn });
            __lst_Roll.Add(new Option() { Key = "C", Title = Lang.RollStatusOptC });

            __lst_Status_Pit.Add(new Option() { Key = "A", Title = Lang.txtRollStatusOptO, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst_Status_Pit.Add(new Option() { Key = "T", Title = Lang.txtRollStatusOptC, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> OptionsStatusPlace { get { return __lst_Status_Place; } }

        public static List<Option> Options_Roll { get { return __lst_Roll; } }

        public static List<Option> OptionsStatusPit { get { return __lst_Status_Pit; } }
    }
}