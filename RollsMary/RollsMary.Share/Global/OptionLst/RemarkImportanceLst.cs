using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class RemarkImportanceLst {
        private static List<Option> __lst = new List<Option>();

        static RemarkImportanceLst() {
            __lst.Add(new Option() { Key = "1", Title = "1", Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#666666") });
            __lst.Add(new Option() { Key = "2", Title = "2", Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#85B624") });
            __lst.Add(new Option() { Key = "3", Title = "3", Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#0C6ED1") });
            __lst.Add(new Option() { Key = "4", Title = "4", Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#E89109") });
            __lst.Add(new Option() { Key = "5", Title = "5", Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#D81300") });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}