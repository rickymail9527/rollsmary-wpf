using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelChangeCheckInListRp : BaseRp {
        [DataMember]
        public List<GetHotelChangeCheckInListResult> wLst { get; set; }

    }
}