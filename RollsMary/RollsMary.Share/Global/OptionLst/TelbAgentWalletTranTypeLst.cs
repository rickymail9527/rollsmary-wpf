using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbAgentWalletTranTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TelbAgentWalletTranTypeLst() {
            _lst.Add(new Option() { Key = "CS", Title = Lang.global_txtTran });
            _lst.Add(new Option() { Key = "CR", Title = Lang.type_CASHR });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}