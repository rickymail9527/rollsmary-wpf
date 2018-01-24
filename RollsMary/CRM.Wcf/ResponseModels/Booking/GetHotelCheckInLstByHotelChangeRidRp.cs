using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelCheckInLstByHotelChangeRidRp : BaseListRp {
        [DataMember]
        public List<GetHotelCheckInLstByHotelChangeRidResult> wLst { get; set; }
    }
}