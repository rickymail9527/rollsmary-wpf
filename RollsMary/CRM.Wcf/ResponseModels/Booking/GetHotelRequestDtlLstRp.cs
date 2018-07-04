using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetHotelRequestDtlLstRp : BaseRp {
        [DataMember]
        public List<GetHotelRequestDtlLstResult> wLst { get; set; }
    }
}