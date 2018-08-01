using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class HasNotOptLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static HasNotOptLst() {
            _lst.Add(new Option() { Key = "Y", Title = Lang.txtYes });
            _lst.Add(new Option() { Key = "N", Title = Lang.wAgentCardCreditTypeNone });

            _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            _lstAll.AddRange(_lst);
        }

        public static List<Option> Options { get { return _lst; } }
        public static List<Option> Options_All {
            get {
                return _lstAll;
            }
        }
    }
}
