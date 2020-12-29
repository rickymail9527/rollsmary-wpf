using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPServiceStaffListRp : BaseListRp {
        [DataMember]
        public List<GetVIPServiceStaffListResult> wLst { get; set; }

    }
}