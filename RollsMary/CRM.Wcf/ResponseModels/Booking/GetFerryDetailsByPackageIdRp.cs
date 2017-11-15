using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetFerryDetailsByPackageIdRp : BaseListRp {
        [DataMember]
        public List<GetFerryDetailsByPackageIdResult> wLst { get; set; }
    }
}