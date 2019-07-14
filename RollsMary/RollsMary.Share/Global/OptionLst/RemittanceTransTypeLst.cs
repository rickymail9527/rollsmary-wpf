using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class RemittanceTransTypeLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static RemittanceTransTypeLst() {
            _lst.Add(new Option() { Key = "CS", Title = Lang.wRemittanceDeposit , Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            _lst.Add(new Option() { Key = "CR", Title = Lang.wRemittanceWithdraw , Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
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