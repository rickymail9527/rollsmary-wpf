using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetTravelAgencyListRp : BaseRp {
        [DataMember]
        public List<GetTravelAgencyList_BookingResult> wLst { get; set; }
    }
}