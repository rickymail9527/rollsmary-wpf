using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.BPlay {

    public class BPlayInOutLst {
        private static List<Option> __lst = new List<Option>();

        static BPlayInOutLst() {
            __lst.Add(new Option() { Key = "TIPS", Title = Lang.wTIPS, Color = new SolidColorBrush(Colors.Green) });
            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtCash, Color = new SolidColorBrush(Colors.Green) });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}