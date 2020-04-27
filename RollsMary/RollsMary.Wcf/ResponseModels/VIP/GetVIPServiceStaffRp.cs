
using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPServiceStaffRp : BaseListRp {
        [DataMember]
        public List<GetVIPServiceStaffResult> wLst { get; set; }

    }
}