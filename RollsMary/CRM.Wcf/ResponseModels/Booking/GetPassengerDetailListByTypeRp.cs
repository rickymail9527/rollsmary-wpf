using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetPassengerDetailListByTypeRp : BaseRp {
        [DataMember]
        public List<GetPassengerDetailListByType_BookingResult> wLst { get; set; }
    }
}