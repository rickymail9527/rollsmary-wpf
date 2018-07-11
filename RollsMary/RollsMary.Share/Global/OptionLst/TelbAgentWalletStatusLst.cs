using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbAgentWalletStatusLst {
        private static List<Option> _lst = new List<Option>();

        private static List<Option> _unComLst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static TelbAgentWalletStatusLst() {
            _unComLst.Add(new Option() { Key = "O", Title = Lang.wInProgress });
            _unComLst.Add(new Option() { Key = "X", Title = Lang.global_btnCancel });

            _lst.Add(new Option() { Key = "O", Title = Lang.wInProgress });
            _lst.Add(new Option() { Key = "X", Title = Lang.global_btnCancel });
            _lst.Add(new Option() { Key = "C", Title = Lang.Action_Complete });

            _lstAll.Add(new Option { Key = "", Title = Lang.All });
            _lstAll.AddRange(_lst);
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return _lstAll;
            }
        }

        public static List<Option> OptionsUnCom {
            get {
                return _unComLst;
            }
        }
    }
}