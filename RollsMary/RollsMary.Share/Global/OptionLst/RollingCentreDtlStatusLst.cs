
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollingCentreDtlStatusLst {
        private static List<Option> __lst = new List<Option>();

        static RollingCentreDtlStatusLst() {
            __lst.Add(new Option() { Key = "C", Title = Lang.txtHasReturnAmount });
            __lst.Add(new Option() { Key = "O", Title = Lang.txtHasNotReturnAmount });
            __lst.Add(new Option() { Key = "V", Title = Lang.txtHasVotedAmount });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}