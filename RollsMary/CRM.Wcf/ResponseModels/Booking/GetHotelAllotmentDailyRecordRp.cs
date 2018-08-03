using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetHotelAllotmentDailyRecordRp : BaseRp {

        [DataMember]
        public List<GetHotelAllotmentDailyRecordResult> wLst { get; set; }
    }
}