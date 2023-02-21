using System.Collections.Generic;
using System.Windows.Media;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class MTBExchangeTranTypeLst {
        private static List<Option> _lst = new List<Option>();

        static MTBExchangeTranTypeLst() {
            //服務類型的"存款"和"提款"改為"存點","提點". 20180524
            //_lst.Add(new Option() { Key = "CS", Title = Lang.global_txtTran });
            //_lst.Add(new Option() { Key = "CR", Title = Lang.type_CASHR });


            _lst.Add(new Option() { Key = "CR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            _lst.Add(new Option() { Key = "CS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });
            _lst.Add(new Option() { Key = "CSP", Title = Lang.ActionType_CASH_IN, Color = new SolidColorBrush(Colors.Green) });
            _lst.Add(new Option() { Key = "CRP", Title = Lang.ActionType_CASH_OUT, Color = new SolidColorBrush(Colors.Red) });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
