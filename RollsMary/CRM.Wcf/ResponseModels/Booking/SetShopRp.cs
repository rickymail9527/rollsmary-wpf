using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetShopRp : BaseListRp {

        [DataMember]
        public List<SetShopResult> wLst { get; set; }
    }
}