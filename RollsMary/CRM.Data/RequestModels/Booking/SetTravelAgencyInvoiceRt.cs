using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetTravelAgencyInvoiceRt : BaseListRt {
        [DataMember]
        public List<SetTravelAgencyInvoiceResult> pLst { get; set; }
    }
}