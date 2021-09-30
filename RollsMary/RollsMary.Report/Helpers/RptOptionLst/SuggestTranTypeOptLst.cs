using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class SuggestTranTypeOptLst : OptionLstBase {
        public SuggestTranTypeOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "COMP", Title = Lang.wComp });
                Options.Add(new Option() { Key = "DEPT", Title = Lang.txtDept });
                Options.Add(new Option() { Key = "USER", Title = Lang.txtStaff });
            }
        }

        public List<Option> Options { get; private set; }
    }
}