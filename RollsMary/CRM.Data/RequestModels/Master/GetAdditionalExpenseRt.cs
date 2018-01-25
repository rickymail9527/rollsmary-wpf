using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetAdditionalExpenseRt : BaseListRt {
        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public DateTime? pFromDebitDt { get; set; }

        [DataMember]
        public DateTime? pToDebitDt { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public long? pDebitCounterRid { get; set; }

        [DataMember]
        public string pReqDeptCd { get; set; }

        [DataMember]
        public string pFollowUpDeptCd { get; set; }

        [DataMember]
        public string pReceiptNo { get; set; }

        [DataMember]
        public string pExpenseType { get; set; }

        [DataMember]
        public string pExpenseSubType { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public long pwBookingId { get; set; }
    }
}
