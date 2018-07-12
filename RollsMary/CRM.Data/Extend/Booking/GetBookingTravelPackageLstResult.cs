using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingTravelPackageLstResult {
        private bool _wIsTravelPackageType;
        
        [DataMember]
        public bool wIsTravelPackageType {
            get { return _wIsTravelPackageType; }
            set { _wIsTravelPackageType = wPkgTypeCd == "PACKAGE" ? true : false; }
        }

    }
}
