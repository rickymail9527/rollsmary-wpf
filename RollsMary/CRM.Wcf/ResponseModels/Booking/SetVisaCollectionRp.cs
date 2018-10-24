using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetVisaCollectionRp : BaseRp {
        [DataMember]
        public List<SetVisaCollectionResult> wLst { get; set; }
    }
}