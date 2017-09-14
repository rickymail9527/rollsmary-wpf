using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingVisaRt : BaseListRt {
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
        public List<MultipleSelection<string>> pTicketCollectionCdXML { get; set; }

        [DataMember]
        public string pIsTicketCollected { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }

        [DataMember]
        public Int64 pwTravelPackageRid { get; set; }

        [DataMember]
        public string pwTravelPackageStatus { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }
    }
}
