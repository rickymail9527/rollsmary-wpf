using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class EasyBetGameHistTypeLst {
        private static List<Option> _list = new List<Option>();

        static EasyBetGameHistTypeLst() {
            _list.Add(new Option() { Key = "FOR", Title = Lang.txtCustomerCheckOut });
            _list.Add(new Option() { Key = "BH", Title = Lang.txtCustomerBet });
            _list.Add(new Option() { Key = "GRN", Title = Lang.txtFundIn });
            _list.Add(new Option() { Key = "GRR", Title = Lang.txtFundIn });
        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }
    }
}
