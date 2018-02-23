using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShowTicketBookingLstRt : BaseListRt {
        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public DateTime? pFromDt { get; set; }

        [DataMember]
        public DateTime? pToDt { get; set; }

        [DataMember]
        public char? pTicketReady { get; set; }

        [DataMember]
        public long? pTicketCollectionPointRid { get; set; }

        [DataMember]
        public char? pIsCollected { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public long? pDebitCounterRid { get; set; }

        [DataMember]
        public string pRequestDeptCd { get; set; }

        [DataMember]
        public string pFollowUpDeptCd { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public long pTravelPkgRid { get; set; }

        [DataMember]
        public Int64 @pBookingRefRid { get; set; }
    }
}
