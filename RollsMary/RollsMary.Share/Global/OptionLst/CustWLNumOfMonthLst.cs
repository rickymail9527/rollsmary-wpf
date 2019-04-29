using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class CustWLNumOfMonthLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __lstAll = new List<Option>();

        static CustWLNumOfMonthLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtOneMth, Color = new SolidColorBrush(Colors.Black) });
            __lst.Add(new Option() { Key = "3", Title = Lang.txtThreeMth, Color = new SolidColorBrush(Colors.Black) });
            __lst.Add(new Option() { Key = "6", Title = Lang.txtSixMth, Color = new SolidColorBrush(Colors.Cyan) });

            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_ALL { get { return __lstAll; } }
    }
}