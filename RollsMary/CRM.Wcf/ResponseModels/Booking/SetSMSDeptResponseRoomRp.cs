using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class SetSMSDeptResponseRoomRp : BaseRp {
        [DataMember]
        public List<SetSMSDeptResponseRoomResult> wLst { get; set; }
    }
}