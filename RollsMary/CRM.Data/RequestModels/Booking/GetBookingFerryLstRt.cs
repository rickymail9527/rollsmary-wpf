using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingFerryLstRt : BaseListRt {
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
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public string pReqDeptCode { get; set; }

        [DataMember]
        public string pFollowUpDeptCode { get; set; }

        [DataMember]
        public string pClassCd { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pTicketCollectionCdXML { get; set; }

        [DataMember]
        public string pIsTicketCollected { get; set; }

        [DataMember]
        public char? pWaived { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public long? pTravelAgencyRid { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pTicketTypeXML { get; set; }

        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pFromDebitDate { get; set; }

        [DataMember]
        public string pToDebitDate { get; set; }

        [DataMember]
        public string pFromDepartureDate { get; set; }

        [DataMember]
        public string pToDepartureDate { get; set; }

        [DataMember]
        public string pDebitDate { get; set; }

        [DataMember]
        public string pURLType { get; set; }

    }
}