using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetAllotmentsofFerryRecordRt : BaseListRt {
        [DataMember]
        public List<SetAllotmentsofFerryRecordResult> pLst { get; set; }

    }
}