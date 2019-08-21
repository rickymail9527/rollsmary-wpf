using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class RemittanceTransTypeLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static RemittanceTransTypeLst() {
            _lst.Add(new Option() { Key = "CS3", Title = Lang.type_CS, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            _lst.Add(new Option() { Key = "CR3", Title = Lang.type_CR, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
            _lst.Add(new Option() { Key = "CR8", Title = Lang.type_CS, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            _lst.Add(new Option() { Key = "CS8", Title = Lang.type_CR, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
        }

        public static List<Option> Options { get { return _lst; } }

        public static List<Option> OptionsAll {
            get {
                if (_lstAll.Count == 0) {
                    _lstAll.Add(new Option() { Key = "", Title = Lang.global_txtAll });
                    foreach (Option _item in _lst) {
                        _lstAll.Add(_item);
                    }
                }
                return _lstAll;
            }
        }
    }
}