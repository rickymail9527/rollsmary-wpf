using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAddExpDetailsByPackageIdRp : BaseListRp {
        [DataMember]
        public List<GetAddExpDetailsByPackageIdResult> wLst { get; set; }
    }
}