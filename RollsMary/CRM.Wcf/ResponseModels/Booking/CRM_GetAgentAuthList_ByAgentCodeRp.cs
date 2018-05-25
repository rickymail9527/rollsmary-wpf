using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class CRM_GetAgentAuthList_ByAgentCodeRp : BaseListRp {
        [DataMember]
        public List<CRM_GetAgentAuthList_ByAgentCode_BookingResult> wLst { get; set; }
    }
}