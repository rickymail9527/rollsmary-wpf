using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAgentChipsByCage_CRMRp : BaseListRp {
        [DataMember]
        public List<GetAgentChipsByCage_CRMResult> wLst { get; set; }
    }
}