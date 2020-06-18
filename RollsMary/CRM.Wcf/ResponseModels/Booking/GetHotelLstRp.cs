using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelLstRp : BaseRp {
        [DataMember]
        public List<GetHotelLst_BookingResult> wLst { get; set; }
    }
}