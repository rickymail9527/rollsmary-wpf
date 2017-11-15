using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetCheckInServiceRt : BaseListRt {
        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public long pPackageId { get; set; }

        [DataMember]
        public List<GetCheckInService_MasterResult> pLst { get; set; }

    }
}