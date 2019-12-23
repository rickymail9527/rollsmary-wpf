using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInForPassengerRp : BaseRp {
        [DataMember]
        public List<GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult> wLst { get; set; }
    }
}