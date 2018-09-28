using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetTravelAgencyInvoiceRp : BaseRp {
        [DataMember]
        public List<SetTravelAgencyInvoiceResult> wLst { get; set; }

        [DataMember]
        public long wTravelAgencyRid { get; set; }
    }
}