using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbAgentWalletTranTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TelbAgentWalletTranTypeLst() {
            //服務類型的"存款"和"提款"改為"存點","提點". 20180524
            //_lst.Add(new Option() { Key = "CS", Title = Lang.global_txtTran });
            //_lst.Add(new Option() { Key = "CR", Title = Lang.type_CASHR });

            _lst.Add(new Option() { Key = "CS", Title = Lang.ActionType_CASH_IN });
            _lst.Add(new Option() { Key = "CR", Title = Lang.ActionType_CASH_OUT });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
