using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingHeliRt : BaseListRt {
        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public DateTime? pFromDebitDt { get; set; }

        [DataMember]
        public DateTime? pToDebitDt { get; set; }

        [DataMember]
        public DateTime? pFromDepartureDt { get; set; }

        [DataMember]
        public DateTime? pToDepartureDt { get; set; }

        [DataMember]
        public long? pRouteRid { get; set; }

        [DataMember]
        public DateTime? pDebitDt { get; set; }

        [DataMember]
        public long? pDebitCounterRid { get; set; }

        [DataMember]
        public string pReqDeptCd { get; set; }

        [DataMember]
        public string pFollowUpDeptCd { get; set; }

        [DataMember]
        public string pReceiptNo { get; set; }

        [DataMember]
        public long? pSupplierRid { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public Int64 pBookingRefRid { get; set; }
    }
}

