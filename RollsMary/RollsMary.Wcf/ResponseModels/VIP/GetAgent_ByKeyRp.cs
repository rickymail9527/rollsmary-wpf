using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Data.DataContext.VIPContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetAgent_ByKeyRp : BaseListRp {
        [DataMember]
        public List<GetAgent_ByKeyResult> wLst { get; set; }

    }
}