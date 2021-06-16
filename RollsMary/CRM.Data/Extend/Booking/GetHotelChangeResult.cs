using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetHotelChangeResult {
        [DataMember]
        public string wDebitDate { get; set; }

        [DataMember]
        public string wOriStartDt { get; set; }

        [DataMember]
        public string wOriEndDt { get; set; }

        [DataMember]
        public string wNewStartDt { get; set; }

        [DataMember]
        public string wNewEndDt { get; set; }
    }
}
