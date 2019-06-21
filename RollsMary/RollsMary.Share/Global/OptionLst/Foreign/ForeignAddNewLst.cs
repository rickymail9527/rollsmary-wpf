using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Foreign {

    public class ForeignAddNewLst {
        private static List<Option> __lst = new List<Option>();
        

        static ForeignAddNewLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtForeignWholeTour});
            __lst.Add(new Option() { Key = "2", Title = Lang.txtForeignPerson});
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}