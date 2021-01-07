using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetShowRp : BaseRp {
        [DataMember]
        public List<GetShow_BookingResult> wLst { get; set; }
    }
}