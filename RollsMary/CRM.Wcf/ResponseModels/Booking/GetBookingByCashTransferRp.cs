using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingByCashTransferRp : BaseListRp {
        [DataMember]
        public List<GetBookingByCashTransferResult> wLst { get; set; }
    }
}