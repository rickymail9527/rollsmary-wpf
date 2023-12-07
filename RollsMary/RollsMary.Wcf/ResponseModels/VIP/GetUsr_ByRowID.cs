using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Data.DataContext.VIPContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetUsr_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetUsr_ByRowIDResult> wLst { get; set; }

    }
}