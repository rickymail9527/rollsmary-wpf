using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingByCashTransferRt : BaseListRt {
        [DataMember]
        public DateTime? pCrtDt { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }
    }
}
