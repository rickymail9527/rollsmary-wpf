using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferByBookingRt : BaseListRt {
        [DataMember]
        public string pOutAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pCrtDt { get; set; }
    }
}
