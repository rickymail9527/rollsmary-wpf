using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {
    public class OpenTranRequestStatusLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static OpenTranRequestStatusLst() {
            __lst.Add(new Option() { Key = "P", Title = Lang.txtOTRStatus_P, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F5A623")) });
            __lst.Add(new Option() { Key = "O", Title = Lang.txtOTRStatus_O, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F5A623")) });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtOTRStatus_C, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#18661F")) });
            __lst.Add(new Option() { Key = "R", Title = Lang.txtOTRStatus_R, Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#F05050")) });

            __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}
