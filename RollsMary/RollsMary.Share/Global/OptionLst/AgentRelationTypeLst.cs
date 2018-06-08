using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentRelationTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentRelationTypeLst() {
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.txtRelateAgent });
            __lst.Add(new Option() { Key = "AUTHORIZER", Title = Lang.txtAUTHORIZER });
            __lst.Add(new Option() { Key = "BROTHER", Title = Lang.txtBROTHER });
            __lst.Add(new Option() { Key = "CHILD", Title = Lang.txtChild });
            __lst.Add(new Option() { Key = "COUSIN", Title = Lang.txtCOUSIN });
            __lst.Add(new Option() { Key = "PARENT", Title = Lang.txtPARENT });
            __lst.Add(new Option() { Key = "SISTER", Title = Lang.txtSISTER });
            __lst.Add(new Option() { Key = "SPOUSE", Title = Lang.txtSPOUSE });
            __lst.Add(new Option() { Key = "STAFF", Title = Lang.txtSTAFF2 });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
