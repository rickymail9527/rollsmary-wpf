using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetAirTicketRouteLstResult {
        [DataMember]
        public string wTakeOffDateTime { get; set; }

        [DataMember]
        public string wArrivalDateTime { get; set; }

    }
}
