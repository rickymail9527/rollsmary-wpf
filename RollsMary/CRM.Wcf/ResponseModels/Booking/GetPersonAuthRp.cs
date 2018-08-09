using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetPersonAuthRp : BaseRp {
        [DataMember]
        public List<GetPersonAuth_BookingResult> wLst { get; set; }
    }
}