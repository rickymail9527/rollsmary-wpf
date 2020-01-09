using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class RemittanceTransTypeLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        private static List<Option> _lst_rpt = new List<Option>();
        private static List<Option> _lstAll_rpt = new List<Option>();

        static RemittanceTransTypeLst() {
            _lst.Add(new Option() { Key = "CS3", Title = Lang.type_CS, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            _lst.Add(new Option() { Key = "CR3", Title = Lang.type_CR, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
            _lst.Add(new Option() { Key = "CR7", Title = Lang.type_CS, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            _lst.Add(new Option() { Key = "CS7", Title = Lang.type_CR, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });

            _lst_rpt.Add(new Option() { Key = "CS3", Title = Lang.wRemittanceDeposit, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
            _lst_rpt.Add(new Option() { Key = "CR3", Title = Lang.wRemittanceWithdraw, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#FF0000") });
            _lst_rpt.Add(new Option() { Key = "CR7", Title = Lang.Action_Refund, Color = (SolidColorBrush)new BrushConverter().ConvertFrom("#04B431") });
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

        public static List<Option> OptionsAll_Rpt {
            get {
                if (_lstAll_rpt.Count == 0) {
                    _lstAll_rpt.Add(new Option() { Key = "", Title = Lang.global_txtAll });
                    foreach (Option _item in _lst_rpt) {
                        _lstAll_rpt.Add(_item);
                    }
                }
                return _lstAll_rpt;
            }
        }
    }
}