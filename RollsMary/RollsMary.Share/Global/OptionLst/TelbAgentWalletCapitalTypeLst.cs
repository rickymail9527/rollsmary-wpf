using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbAgentWalletCapitalTypeLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstTelbAPlay = new List<Option>();

        static TelbAgentWalletCapitalTypeLst() {
            _lst.Add(new Option() { Key = "CHIPB", Title = Lang.global_txtChipTranTypeB });
            _lst.Add(new Option() { Key = "MARKER", Title = Lang.CashTypeIOU });
            //2019-05-10  SCM V3 (OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型) 
            //_lstTelbAPlay.AddRange(_lst);
            _lstTelbAPlay.Add(new Option() { Key = "CHIPB_MARKER", Title = "現金點/貸款點" });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }


        public static List<Option> OptionsTelbAPlay {
            get {
                return _lstTelbAPlay;
            }
        }
    }
}
