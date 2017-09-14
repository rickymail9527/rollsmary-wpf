using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingPrivatePlaneRt : BaseListRt {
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
        public long? pSupplier { get; set; }

        [DataMember]
        public long? pDepartureAirportRid { get; set; }

        [DataMember]
        public DateTime? pTakeOffDt { get; set; }

        [DataMember]
        public long? pArrivalAirportRid { get; set; }

        [DataMember]
        public DateTime? pArrivalDt { get; set; }

        [DataMember]
        public string pPaymentMethod { get; set; }

        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public Int64 pTravelPackageRid { get; set; }

        [DataMember]
        public string pTravelPackageStatus { get; set; }

        [DataMember]
        public long? pBookingPrivatePlaneRid { get; set; }

        [DataMember]
        public List<GetBookingPrivatePlaneResult> pLst { get; set; }

    }
}


