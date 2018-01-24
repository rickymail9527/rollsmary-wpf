using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetHotelRequestDtlRp : BaseListRp {
        [DataMember]
        public List<SetHotelRequestDtlResult> wLst { get; set; }
    }
}