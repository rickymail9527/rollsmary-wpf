using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetTravelAgencyLstRp : BaseRp {
        [DataMember]
        public List<GetTravelAgencyLst_BookingResult> wLst { get; set; }
    }
}