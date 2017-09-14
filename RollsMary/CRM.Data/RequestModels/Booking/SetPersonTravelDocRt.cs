using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetPersonTravelDocRt : BaseListRt {
        [DataMember]
        public List<SetPersonTravelDocResult> pLst { get; set; }
    }
}