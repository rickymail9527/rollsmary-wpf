using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetPickUpPlaceRt : BaseListRt {

        [DataMember]
        public List<SetPickUpPlaceResult> pLst { get; set; }

    }
}
