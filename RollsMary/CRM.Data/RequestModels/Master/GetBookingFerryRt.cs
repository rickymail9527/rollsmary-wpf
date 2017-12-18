using CRM.Data.DataContext.MasterDataContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingFerryRt : BaseListRt {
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
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public long? pDebitCounterRid { get; set; }

        [DataMember]
        public string pReqDeptCode { get; set; }

        [DataMember]
        public string pFollowUpDeptCode { get; set; }

        [DataMember]
        public string pReceiptNo { get; set; }

        [DataMember]
        public long? pVendorRid { get; set; }

        [DataMember]
        public char? pIsWavied { get; set; }

        [DataMember]
        public string pClassCd { get; set; }

        [DataMember]
        public string pTicketCollectionCd { get; set; }

        [DataMember]
        public char? pIsTicketCollected { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public String pStatus { get; set; }

        [DataMember]
        public Int64 pBookingRefRid { get; set; }

        [DataMember]
        public List<GetBookingFerry_MasterResult> pLst { get; set; }

    }
}