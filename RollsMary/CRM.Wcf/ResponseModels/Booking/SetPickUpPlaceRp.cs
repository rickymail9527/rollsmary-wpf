using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetPickUpPlaceRp : BaseListRp {

        [DataMember]
        public List<SetPickUpPlaceResult> wLst { get; set; }
    }
}