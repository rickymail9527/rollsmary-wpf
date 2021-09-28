using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollTranDtlStatusLst {
        private static List<Option> __lst = new List<Option>();

        static RollTranDtlStatusLst() {
            __lst.Add(new Option() { Key = "SUSPEND", Title = Lang.txtRollTranDtlStatus_SUSPEND });
            __lst.Add(new Option() { Key = "ACTIVE", Title = Lang.txtRollTranDtlStatus_ACTIVE });
            __lst.Add(new Option() { Key = "FINISHED", Title = Lang.txtRollTranDtlStatus_FINISHED });
        }

        public static List<Option> Options { get { return __lst; } }




    }
}
