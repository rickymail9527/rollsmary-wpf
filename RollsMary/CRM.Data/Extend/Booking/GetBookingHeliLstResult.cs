using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingHeliLstResult {
        [DataMember]
        public string wRouteFromAndTo { get; set; }
    }
}
