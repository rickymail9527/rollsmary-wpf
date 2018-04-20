using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetUpdateFerryHelicopterTicketsCostRt : BaseListRt {
        [DataMember]
        public List<SetUpdateFerryHelicopterTicketsCostResult> pLst { get; set; }

    }
}