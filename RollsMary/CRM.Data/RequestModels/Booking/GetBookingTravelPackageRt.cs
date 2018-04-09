using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetBookingTravelPackageRt : BaseListRt {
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
        public string pDeptCd { get; set; }

        [DataMember]
        public string pPaymentMethod { get; set; }

        [DataMember]
        public DateTime? pStartDt { get; set; }

        [DataMember]
        public DateTime? pEndDt { get; set; }

        [DataMember]
        public string pDestCd { get; set; }

        [DataMember]
        public string pPkgTypeCd { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public long pwBookingId { get; set; }

        [DataMember]
        public string pFromDebitDate { get; set; }

        [DataMember]
        public string pToDebitDate { get; set; }

        [DataMember]
        public string pStartDate { get; set; }

        [DataMember]
        public string pEndDate { get; set; }
    }
}
