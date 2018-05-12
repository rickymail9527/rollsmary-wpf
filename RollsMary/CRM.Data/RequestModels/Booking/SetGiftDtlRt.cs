using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetGiftDtlRt : BaseListRt {

        [DataMember]
        public List<SetGiftDtlResult> pLst { get; set; }

    }
}
