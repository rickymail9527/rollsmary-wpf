using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAirTicketDetailsByPackageIdRp : BaseListRp {
        [DataMember]
        public List<GetAirTicketDetailsByPackageIdResult> wLst { get; set; }
    }
}