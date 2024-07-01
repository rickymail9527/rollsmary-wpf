using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingPickUpLstRt : BaseListRt {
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
        public string pOrderNo { get; set; }
        //2024-06-28 Osborn fix, OP#1305
        [DataMember]
        public DateTime? pFromApplyDt { get; set; }
        //2024-06-28 Osborn fix, OP#1305
        [DataMember]
        public DateTime? pToApplyDt { get; set; }

        [DataMember]
        public string pServiceType { get; set; }

        [DataMember]
        public string pPaymentMethod { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pFromDebitDate { get; set; }

        [DataMember]
        public string pToDebitDate { get; set; }

        //2024-06-28 Osborn fix, OP#1305
        [DataMember]
        public string pFromApplyDate { get; set; }
        //2024-06-28 Osborn fix, OP#1305
        [DataMember]
        public string pToApplyDate { get; set; }
    }
}
