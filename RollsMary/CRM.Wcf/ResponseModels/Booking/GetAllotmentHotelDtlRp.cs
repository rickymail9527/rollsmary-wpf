using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetAllotmentHotelDtlRp : BaseListRp {

        [DataMember]
        public List<GetAllotmentHotelDtl_BookingResult> wLst { get; set; }
    }
}