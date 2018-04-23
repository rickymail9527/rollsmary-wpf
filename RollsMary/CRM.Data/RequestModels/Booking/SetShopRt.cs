using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetShopRt : BaseListRt {

        [DataMember]
        public List<SetShopResult> pLst { get; set; }

    }
}
