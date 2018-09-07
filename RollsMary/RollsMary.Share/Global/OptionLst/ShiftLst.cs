using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class ShiftLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __lstAll = new List<Option>();

        private static List<Option> __lstFollow = new List<Option>();

        static ShiftLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.type_Shift1, Color = new SolidColorBrush(Colors.Black) });
            __lst.Add(new Option() { Key = "2", Title = Lang.type_Shift2, Color = new SolidColorBrush(Colors.Black) });
            __lst.Add(new Option() { Key = "3", Title = Lang.type_Shift3, Color = new SolidColorBrush(Colors.Cyan) });

            __lstAll.Add(new Option() { Key = "4", Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);

            __lstFollow.AddRange(__lst);
            __lstFollow.Add(new Option() { Key = "4", Title = Lang.type_Shift4 });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_ALL { get { return __lstAll; } }

        public static List<Option> Options_Follow { get { return __lstFollow; } }
    }
}