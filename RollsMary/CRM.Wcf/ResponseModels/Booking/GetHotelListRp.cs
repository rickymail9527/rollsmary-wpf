using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelListRp : BaseRp {
        [DataMember]
        public List<GetHotelListResult> wLst { get; set; }
    }
}