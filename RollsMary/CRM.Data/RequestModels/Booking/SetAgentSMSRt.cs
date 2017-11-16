using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetAgentSMSRt: BaseListRt {

        [DataMember]
        public List<SetAgentSMSResult> pLst { get; set; }
        

    }
}