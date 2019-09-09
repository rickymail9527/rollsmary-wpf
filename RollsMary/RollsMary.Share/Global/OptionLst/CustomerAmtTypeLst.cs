using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class CustomerAmtTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CustomerAmtTypeLst() {
            __lst.Add(new Option() { Key = "L", Title = Lang.global_txtLarge + Lang.global_txtAmt, Color = new SolidColorBrush(Color.FromArgb(255, 214,201, 142)) });
            __lst.Add(new Option() { Key = "", Title = Lang.global_txtNormal + Lang.global_txtAmt, Color = new SolidColorBrush(Color.FromRgb(125,177,89)) });
            __lst.Add(new Option() { Key = "S", Title = Lang.global_txtAgentTypeShare , Color = new SolidColorBrush(Color.FromRgb(120,92,174)) });
            __lst.Add(new Option() { Key = "EMPTY", Title = "", Color = new SolidColorBrush(Colors.Transparent) });
            //__lst.Add(new Option() { Key = "S", Title = Lang.global_txtSmall + Lang.global_txtAmt, Color = new SolidColorBrush(Colors.DarkGoldenrod) });
            //__lst.Add(new Option() { Key = "C", Title = Lang.global_txtSmall + Lang.global_txtAmt, Color = new SolidColorBrush(Colors.DarkGoldenrod) });
        }

        public static ReadOnlyCollection<Option> Options { get { return new ReadOnlyCollection<Option>(__lst); } }
    }
}