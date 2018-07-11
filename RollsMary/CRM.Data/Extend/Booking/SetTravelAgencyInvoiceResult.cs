using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class SetTravelAgencyInvoiceResult {
        [DataMember]
        public string wStartDt { get; set; }

        [DataMember]
        public string wEndDt { get; set; }
    }
}
