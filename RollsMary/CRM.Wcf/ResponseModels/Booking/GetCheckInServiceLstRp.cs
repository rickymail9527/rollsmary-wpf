using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Wcf.ResponseModels.Booking {
    public class GetCheckInServiceLstRp : BaseRp {
        [DataMember]
        public List<GetCheckInServiceLstResult> wLst { get; set; }
    }
}