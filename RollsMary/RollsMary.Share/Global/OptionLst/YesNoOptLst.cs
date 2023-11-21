using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class YesNoOptLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        private static List<Option> _lstAllEmpty = new List<Option>();
        private static List<Option> _lstNoEmptyList = new List<Option>();

        static YesNoOptLst() {
            _lst.Add(new Option() { Key = "Y", Title = Lang.global_txtYes });
            _lst.Add(new Option() { Key = "N", Title = Lang.global_txtNo });

            _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            _lstAll.AddRange(_lst);

            _lstAllEmpty.Add(new Option() { Key = "", Title = string.Empty });
            _lstAllEmpty.AddRange(_lst);

            _lstNoEmptyList.Add(new Option() { Key = "Y", Title = "Y" });
            _lstNoEmptyList.Add(new Option() { Key = "N", Title = "" });

        }

        public static List<Option> Options { get { return _lst; } }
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

        public static List<Option> Options_AllNoEmptyList {
            get {
                return _lstNoEmptyList;
            }
        }
    }
}
