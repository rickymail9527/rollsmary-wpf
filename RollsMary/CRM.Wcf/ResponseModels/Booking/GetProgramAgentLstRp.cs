using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetProgramAgentLstRp : BaseRp {
        [DataMember]
        public List<GetProgramAgentLstResult> wLst { get; set; }
    }
}