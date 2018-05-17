using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingTravelPackageRp : BaseRp {
        [DataMember]
        public List<ActionBookingTravelPackageResult> wLst { get; set; }

        [DataMember]
        public long? wBookingRowID { get; set; }

        [DataMember]
        public long? wTravelPackageRowID { get; set; }

        [DataMember]
        public long? wBookingRid { get; set; }
    }
}