using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetHotelAllotmentDailyRecordRp : BaseListRp {

        [DataMember]
        public List<GetHotelAllotmentDailyRecordResult> wLst { get; set; }
    }
}