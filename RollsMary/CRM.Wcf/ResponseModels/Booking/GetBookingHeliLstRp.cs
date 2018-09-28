using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetBookingHeliLstRp : BaseRp {

        [DataMember]
        public List<GetBookingHeliLstResult> wLst { get; set; }

    }
}