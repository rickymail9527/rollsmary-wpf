using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingVisaLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pFromDebitDt { get; set; }

        [DataMember]
        public DateTime? pToDebitDt { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public string pReqDeptCode { get; set; }

        [DataMember]
        public string pFollowUpDeptCode { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public long? pTravelAgencyRid { get; set; }

        [DataMember]
        public DateTime? pApplyDt { get; set; }

        [DataMember]
        public string pPlaceOfIssue { get; set; }

        [DataMember]
        public string pPaymentMethod { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pTicketCollectionCdXML { get; set; }

        [DataMember]
        public string pIsTicketCollected { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public long pTravelPackageRid { get; set; }

        [DataMember]
        public string pTravelPackageStatus { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pFromDebitDate { get; set; }

        [DataMember]
        public string pToDebitDate { get; set; }

        [DataMember]
        public string pApplyDate { get; set; }

        //2024-10-09 Osborn add , OP#1345
        [DataMember]
        public string pProcessStatus { get; set; }

    }
}
