using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ActionStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static ActionStatusOptLst() {
            __lst.Add(new Option() { Key = "-1", Title = "--" });
            __lst.Add(new Option() { Key = "1", Title = Lang.action_DELETE_type });
            __lst.Add(new Option() { Key = "2", Title = Lang.action_INSERT_type });
            __lst.Add(new Option() { Key = "3", Title = Lang.action_EDIT_type });
            __lst.Add(new Option() { Key = "4", Title = Lang.action_SKIP_type });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}