using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetRestaurantSettingByNameRp : BaseListRp {
        [DataMember]
        public List<GetRestaurantSettingByName_BookingResult> wLst { get; set; }
    }
}