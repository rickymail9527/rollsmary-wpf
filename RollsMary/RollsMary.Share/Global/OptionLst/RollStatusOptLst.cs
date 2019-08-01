using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class RollStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lst_Roll = new List<Option>();
        private static List<Option> __lst_AT = new List<Option>();
        private static List<Option> __lst_Status_Place = new List<Option>();
        private static List<Option> __lst_Roll_ATA = new List<Option>();
        private static List<Option> __lst_Roll_ATA_All = new List<Option>();
        private static List<Option> __lst_Roll_ATA_Hdr = new List<Option>();
        private static List<Option> __lst_Roll_ATA_Hdr_All = new List<Option>();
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

            __lst_AT.Add(new Option() { Key = "A", Title = Lang.RollStatusOptO, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst_AT.Add(new Option() { Key = "T", Title = Lang.RollStatusOptC, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

            __lst_Status_Pit.Add(new Option() { Key = "A", Title = Lang.txtRollStatusOptO, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst_Status_Pit.Add(new Option() { Key = "T", Title = Lang.txtRollStatusOptC, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
            __lst_Roll_ATA.Add(new Option() { Key = "O", Title = Lang.RollStatusOptO, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst_Roll_ATA.Add(new Option() { Key = "OR", Title = Lang.txtOnHold, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
            __lst_Roll_ATA.Add(new Option() { Key = "C", Title = Lang.RollStatusOptC, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

            __lst_Roll_ATA_All.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lst_Roll_ATA_All.AddRange(__lst_Roll_ATA);

            __lst_Roll_ATA_Hdr.Add(new Option() { Key = "O", Title = Lang.RollStatusOptO, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            __lst_Roll_ATA_Hdr.Add(new Option() { Key = "C", Title = Lang.RollStatusOptC, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

            __lst_Roll_ATA_Hdr_All.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lst_Roll_ATA_Hdr_All.AddRange(__lst_Roll_ATA_Hdr);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> OptionsStatusPlace { get { return __lst_Status_Place; } }

        public static List<Option> Options_Roll { get { return __lst_Roll; } }

        public static List<Option> Options_AT { get { return __lst_AT; } }

        public static List<Option> Options_Roll_ATA { get { return __lst_Roll_ATA; } }
        public static List<Option> OptionsStatusPit { get { return __lst_Status_Pit; } }
        public static List<Option> Options_Roll_ATA_All { get { return __lst_Roll_ATA_All; } }

        public static List<Option> Options_Roll_ATA_Hdr { get { return __lst_Roll_ATA_Hdr; } }

        public static List<Option> Options_Roll_ATA_Hdr_All { get { return __lst_Roll_ATA_Hdr_All; } }
    }
}