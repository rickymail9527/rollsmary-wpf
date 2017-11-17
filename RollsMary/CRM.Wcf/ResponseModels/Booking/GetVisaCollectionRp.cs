using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetVisaCollectionRp : BaseListRp {
        [DataMember]
        public List<GetVisaCollectionResult> wLst { get; set; }

    }
}