using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Foreign {

    public class ForeignGameStatusLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ForeignGameStatusLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtStart, Color = new SolidColorBrush(Colors.Green) });
            __lst.Add(new Option() { Key = "2", Title = Lang.txtStop, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "3", Title = Lang.txtCancel, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "4", Title = Lang.typeStatusBPlay_Exit, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "5", Title = Lang.typeStatusBPlay_Settle, Color = new SolidColorBrush(Colors.Red) });

            __lstAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> Options_All {
            get {
                return __lstAll;
            }
        }
    }
}