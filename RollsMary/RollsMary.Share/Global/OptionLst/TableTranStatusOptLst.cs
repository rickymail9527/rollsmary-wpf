using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TableTranStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static TableTranStatusOptLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.txtTableTranStatusOptO });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtTableTranStatusOptC });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}