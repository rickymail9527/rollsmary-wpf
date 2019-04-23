using RollsMary.Data.DataContext.BaseContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class SetDeptCommunicationRp : BaseRp {
        public List<SetDeptCommunicationResult> wLst { get; set; }
    }
}