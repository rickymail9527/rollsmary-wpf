using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelChangeRp : BaseListRp {
        [DataMember]
        public List<GetHotelChangeResult> wLst { get; set; }
    }
}