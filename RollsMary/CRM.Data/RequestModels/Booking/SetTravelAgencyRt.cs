using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetTravelAgencyRt : BaseListRt {

        [DataMember]
        public List<SetTravelAgencyResult> pLst { get; set; }

    }
}
