using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetTransportRp : BaseListRp {

        [DataMember]
        public List<SetTransportResult> wLst { get; set; }
    }
}