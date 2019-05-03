using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;


namespace RollsMary.Share.Global.OptionLst {
    public class GroupMarkerStatusList {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static GroupMarkerStatusList() {

            __lst.Add(new Option() { Key = "O", Title = Lang.txtUnHandle, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtTraded, Color = new SolidColorBrush(Colors.Green) });
            __lst.Add(new Option() { Key = "T", Title = Lang.txtStatusCancel, Color = new SolidColorBrush(Colors.Gray) });


            __lstAll.AddRange(__lst);
            __lstAll.Add(new Option() { Key = " ", Title = Lang.txtAll });


        }


        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
