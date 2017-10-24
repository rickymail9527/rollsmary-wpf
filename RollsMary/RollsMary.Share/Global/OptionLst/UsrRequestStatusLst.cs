using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class UsrRequestStatusLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lst_ALL = new List<Option>();

        static UsrRequestStatusLst() {
            _lst_ALL.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });

            _lst.Add(new Option() { Key = "O", Title = Lang.global_txtInProgress, Color = new SolidColorBrush(Colors.Red) });
            _lst.Add(new Option() { Key = "C", Title = Lang.global_txtComplete, Color = new SolidColorBrush(Colors.Green) });

            _lst_ALL.AddRange(_lst);
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return _lst_ALL;
            }
        }
    }
}