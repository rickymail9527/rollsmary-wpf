using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetAgentSMSRp : BaseListRp {

        [DataMember]
        public List<SetAgentSMSResult> wLst { get; set; }
    }
}