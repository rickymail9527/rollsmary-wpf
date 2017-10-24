using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionPassengerDetailsRp : BaseRp {

        [DataMember]
        public List<ActionPassengerDetailsResult> wLst { get; set; }

    }
}