using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RateTypeOption {
        private static List<Option> __lst = new List<Option>();



        static RateTypeOption() {
            __lst.Add(new Option() { Key = "D", Title = Lang.txtcurrRate });
            __lst.Add(new Option() { Key = "M", Title = Lang.txtCompRateCurrCode });


        }

        public static List<Option> Options { get { return __lst; } }




    }
}