using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerCompOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        private static List<Option> _lstAllEmpty = new List<Option>();

        static PokerCompOptLst() {

            __lst.Add(new Option() { Key = "HKD", Title = Lang.txtHKD });



            _lstAll.Add(new Option() { Key = "0", Title = Lang.typeCompAll });
            _lstAll.AddRange(__lst);

            _lstAllEmpty.Add(new Option() { Key = "", Title = string.Empty });
            _lstAllEmpty.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_All {
            get {
                return _lstAll;
            }
        }

        public static List<Option> Options_AllEmpty {
            get {
                return _lstAllEmpty;
            }
        }
    }
}


