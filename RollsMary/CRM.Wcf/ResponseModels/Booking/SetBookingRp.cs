using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetBookingRp : BaseListRp {
        [DataMember]
        public List<SetBookingResult> wLst { get; set; }
    }
}