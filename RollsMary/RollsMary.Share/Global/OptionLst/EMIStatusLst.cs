using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class HaveBalance {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static HaveBalance() {
            _list.Add(new Option() { Key = "N", Title = Lang.All });
            _list.Add(new Option() { Key = "Y", Title = Lang.txtHaveBalOnly });
        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }
    }

    public class HaveBTM {
        private static List<Option> _list = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static HaveBTM() {
            _list.Add(new Option() { Key = "N", Title = Lang.All });
            _list.Add(new Option() { Key = "Y", Title = Lang.txtHaveBTMOnly });
        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }
    }
}