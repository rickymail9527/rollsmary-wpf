using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetGiftRt : BaseListRt {

        [DataMember]
        public List<SetGiftResult> pLst { get; set; }

    }
}
