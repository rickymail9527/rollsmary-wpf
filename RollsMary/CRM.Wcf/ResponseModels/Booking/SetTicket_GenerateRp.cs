using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetTicket_GenerateRp : BaseListRp {

        [DataMember]
        public List<SetTicket_GenerateResult> wLst { get; set; }
    }
}