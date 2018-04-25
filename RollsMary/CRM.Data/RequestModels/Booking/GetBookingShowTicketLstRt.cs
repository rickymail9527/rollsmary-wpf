using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingShowTicketLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public char? pHaveTicket { get; set; }

        [DataMember]
        public DateTime? pFromDebitDt { get; set; }

        [DataMember]
        public DateTime? pToDebitDt { get; set; }

        [DataMember]
        public DateTime? pFromShowDt { get; set; }

        [DataMember]
        public DateTime? pToShowDt { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pTicketCollectionCdXML { get; set; }

        [DataMember]
        public long? pShowRid { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public string pReqDeptCode { get; set; }

        [DataMember]
        public string pFollowUpDeptCode { get; set; }

        [DataMember]
        public string pIsTicketCollected { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public long pTravelPkgRid { get; set; }

        [DataMember]
        public Int64 @pBookingRefRid { get; set; }

        [DataMember]
        public string pFromDebitDate { get; set; }

        [DataMember]
        public string pToDebitDate { get; set; }

        [DataMember]
        public string pFromShowDate { get; set; }

        [DataMember]
        public string pToShowDate { get; set; }
    }
}
