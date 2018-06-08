using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class IOUTranOAStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static IOUTranOAStatusOptLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.txtOAStatusO });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtOAStatusC });
            __lst.Add(new Option() { Key = "P", Title = Lang.txtOAStatusP });
        }

        public static List<Option> Options {
            get { return __lst; }
        }
    }
}