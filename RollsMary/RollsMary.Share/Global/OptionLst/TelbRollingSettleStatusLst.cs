using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbRollingSettleStatusLst {
        private static List<Option> _lst = new List<Option>();

        private static List<Option> _lstAll = new List<Option>();

        static TelbRollingSettleStatusLst() {
            _lst.Add(new Option() { Key = "O", Title = Lang.wRollingSettleStatus_O });
            _lst.Add(new Option() { Key = "C", Title = Lang.wRollingSettleStatus_C });
            _lst.Add(new Option() { Key = "X", Title = Lang.global_btnCancel });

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
    }
}