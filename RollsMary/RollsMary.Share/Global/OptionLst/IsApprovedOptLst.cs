
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IsApprovedOptLst {
        private static List<Option> __lst = new List<Option>();


        static IsApprovedOptLst() {
            __lst.Add(new Option() { Key = "P", Title = Lang.txtNotApprove });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtIsApprove });



        }

        public static List<Option> Options { get { return __lst; } }


    }
}