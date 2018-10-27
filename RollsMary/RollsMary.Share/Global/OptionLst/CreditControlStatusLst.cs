using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditControlStatusLst {
        private static List<Option> __lst = new List<Option>();

        static CreditControlStatusLst() {
            __lst.Add(new Option() { Key = "T", Title = Lang.typeCreditControl_T, Color = new SolidColorBrush(Colors.Green) });
            __lst.Add(new Option() { Key = "A", Title = Lang.typeCreditControl_A, Color = new SolidColorBrush(Colors.Red) });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}