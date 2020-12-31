using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.BPlay {

    public class BPlayExchangeStatusLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lst_ALL = new List<Option>();

        static BPlayExchangeStatusLst() {
            _lst_ALL.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });

            _lst.Add(new Option() { Key = "Y", Title = Lang.txtBPlayExchangeStatusSuccess, Color = new SolidColorBrush(Colors.Green) });
            _lst.Add(new Option() { Key = "N", Title = Lang.txtBPlayExchangeStatusNone, Color = new SolidColorBrush(Colors.Red) });

            _lst_ALL.AddRange(_lst);
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> Options_ALL {
            get {
                return _lst_ALL;
            }
        }
    }
}