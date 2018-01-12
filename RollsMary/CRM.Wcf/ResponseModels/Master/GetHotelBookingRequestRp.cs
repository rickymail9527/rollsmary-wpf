using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetHotelBookingRequestRp : BaseListRp {
        [DataMember]
        public List<GetHotelBookingRequest_MasterResult> wLst { get; set; }

    }
}