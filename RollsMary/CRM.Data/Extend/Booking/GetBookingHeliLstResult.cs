using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingHeliLstResult {
        private string _wRouteFromAndTo;
        
        [DataMember]
        public string wRouteFromAndTo {
            get { return _wRouteFromAndTo; }
            set { _wRouteFromAndTo = value; }
        }
    }
}
