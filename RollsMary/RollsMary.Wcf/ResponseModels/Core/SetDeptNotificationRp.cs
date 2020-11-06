using RollsMary.Data.DataContext.CoreContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Core {
    public class SetDeptNotificationRp : BaseRp {
        public List<SetDeptNotificationResult> wLst { get; set; }
    }
}