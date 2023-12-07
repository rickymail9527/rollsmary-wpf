
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMContactTranStatusOpt {

        private static List<Option> __lst = new List<Option>();

        static CRMContactTranStatusOpt() {
            __lst.Add(new Option() { Key = "PENDING", Title = Lang.txtCRMStatusPENDING });
            __lst.Add(new Option() { Key = "INPROGRESS", Title = Lang.txtCRMStatusINPROGRESS });
            __lst.Add(new Option() { Key = "FINISHED", Title = Lang.txtCRMStatusFINISHED });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
