using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetBookingPrivatePlaneRp : BaseListRp {
        [DataMember]
        public List<GetBookingPrivatePlane_MasterResult> wLst { get; set; }
    }
}