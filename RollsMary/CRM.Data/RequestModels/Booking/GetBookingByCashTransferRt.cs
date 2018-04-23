using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingByCashTransferRt : BaseListRt {
        [DataMember]
        public DateTime? pCrtDt { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public int pPageNum { get; set; }

        [DataMember]
        public int pPageSize { get; set; }
    }
}
