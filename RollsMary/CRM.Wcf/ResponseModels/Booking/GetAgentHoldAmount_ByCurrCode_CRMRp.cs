using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAgentHoldAmount_ByCurrCode_CRMRp : BaseListRp {
        [DataMember]
        public List<GetAgentHoldAmount_ByCurrCode_CRMResult> wLst { get; set; }
    }
}