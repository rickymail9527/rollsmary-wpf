using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class RemittanceTransTypeLst : OptionLstBase {


        public RemittanceTransTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "CS3", Title = Lang.wRemittanceDeposit, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
                Options.Add(new Option() { Key = "CR3", Title = Lang.wRemittanceWithdraw, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
                Options.Add(new Option() { Key = "CR7", Title = Lang.Action_Refund, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            }
            /* OptionsAll.Add(new Option() { Key = "CS3", Title = Lang.type_CS, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
             OptionsAll.Add(new Option() { Key = "CR3", Title = Lang.type_CR, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
             OptionsAll.Add(new Option() { Key = "CR7", Title = Lang.type_CS, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
             OptionsAll.Add(new Option() { Key = "CS7", Title = Lang.type_CR, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") }); */



        }





    }
}