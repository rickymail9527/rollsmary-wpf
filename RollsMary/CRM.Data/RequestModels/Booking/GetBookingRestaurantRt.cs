using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingRestaurantRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pFromDt { get; set; }

        [DataMember]
        public DateTime? pToDt { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDebitDt { get; set; }

        [DataMember]
        public string pReqDeptCd { get; set; }

        [DataMember]
        public string pFollowUpDeptCd { get; set; }

        [DataMember]
        public long? pTravelPackageRid { get; set; }

        [DataMember]
        public string pTravelPackageStatus { get; set; }

        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pBookingDt { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public string pFromDate { get; set; }

        [DataMember]
        public string pToDate { get; set; }

        [DataMember]
        public string pDebitDate { get; set; }

        [DataMember]
        public string pBookingDate { get; set; }
    }
}
