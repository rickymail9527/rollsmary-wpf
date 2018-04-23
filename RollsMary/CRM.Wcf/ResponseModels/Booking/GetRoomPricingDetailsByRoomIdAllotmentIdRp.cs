using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetRoomPricingDetailsByRoomIdAllotmentIdRp : BaseListRp {
        [DataMember]
        public List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> wLst { get; set; }
    }
}