using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelChangeCheckInListRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public string pPaymentMethod { get; set; }

        [DataMember]
        public string pAction { get; set; }
    }
}
