using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetAgentIdentityRp : BaseRp {

        [DataMember]
        public List<GetAgentIdentityResult> wLst { get; set; }
    }
}