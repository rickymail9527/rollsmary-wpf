using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetTravelAgencyInvoiceRp : BaseListRp {

        [DataMember]
        public List<GetTravelAgencyInvoiceResult> wLst { get; set; }
    }
}