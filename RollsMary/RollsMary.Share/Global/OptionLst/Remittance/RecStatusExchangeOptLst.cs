using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;


namespace RollsMary.Share.Global.OptionLst.Remittance {
    public class RecStatusExchangeOptLst {

        private static List<Option> __lst = new List<Option>();
        static RecStatusExchangeOptLst() {

            __lst.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lst.Add(new Option() { Key = "A", Title = Lang.txtBPlayExchangeStatusNone, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000")} );
            __lst.Add(new Option() { Key = "R", Title = Lang.global_txtInProgress, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
            __lst.Add(new Option() { Key = "T", Title = Lang.txtBPlayExchangeStatusSuccess, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431")});
            __lst.Add(new Option() { Key = "C", Title = Lang.global_btnCancel, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
