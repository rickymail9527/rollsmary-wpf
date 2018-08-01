using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetRestaurantSettingsRp : BaseRp {
        [DataMember]
        public List<GetRestaurantSettings_BookingResult> wLst { get; set; }
    }
}