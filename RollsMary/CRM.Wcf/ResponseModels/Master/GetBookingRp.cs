using CRM.Data.DataContext.MasterDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingRp : BaseListRp {
        [DataMember]
        public List<GetBooking_MasterResult> wLst { get; set; }
    }

}