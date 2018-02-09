using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetPierRt : BaseListRt {

        [DataMember]
        public List<SetPierResult> pLst { get; set; }

    }
}
