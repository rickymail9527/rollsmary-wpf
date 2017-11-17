using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace RollsMary.Share.Global.OptionLst {
    public class AddCapitalStatusLst {
        public static List<Option> __lst = new List<Option>();
        static AddCapitalStatusLst() {
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtYes });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtNo });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
