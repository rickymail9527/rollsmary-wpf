using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelRequestDtlRp : BaseListRp {
        [DataMember]
        public List<GetHotelRequestDtlResult> wLst { get; set; }
    }
}