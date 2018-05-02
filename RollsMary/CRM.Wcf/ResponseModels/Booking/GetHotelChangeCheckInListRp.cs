using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelChangeCheckInListRp : BaseListRp {
        [DataMember]
        public List<GetHotelChangeCheckInListResult> wLst { get; set; }

    }
}