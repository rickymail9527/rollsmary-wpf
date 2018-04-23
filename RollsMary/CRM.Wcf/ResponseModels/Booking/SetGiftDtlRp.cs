using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetGiftDtlRp : BaseListRp {

        [DataMember]
        public List<SetGiftDtlResult> wLst { get; set; }
    }
}