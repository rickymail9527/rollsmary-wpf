
using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPServiceDtlRp : BaseListRp {
        [DataMember]
        public List<GetVIPServiceDtlResult> wLst { get; set; }

    }
}