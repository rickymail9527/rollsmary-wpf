using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbAgentWalletActionTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TelbAgentWalletActionTypeLst() {
            _lst.Add(new Option() { Key = "CASH_IN", Title = Lang.global_txtTran });
            //_lst.Add(new Option() { Key = "ASSIGN_POINT", Title = Lang.type_CASHR });
            //_lst.Add(new Option() { Key = "SETTLE", Title = Lang.global_txtTran });
            _lst.Add(new Option() { Key = "CASH_OUT", Title = Lang.type_CASHR });
            //_lst.Add(new Option() { Key = "PLAY_EXIT_SETTLE", Title = Lang.type_CASHR });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}