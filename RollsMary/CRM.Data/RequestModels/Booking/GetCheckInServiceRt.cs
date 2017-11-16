using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCheckInServiceRt : BaseListRt {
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
        public string pFlightNo { get; set; }

        [DataMember]
        public DateTime? pDepartDt { get; set; }

        [DataMember]
        public DateTime? pArrivalTimeToG15nG16 { get; set; }

        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public char? pVIPRoom { get; set; }

        [DataMember]
        public string pPaymentMethod { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public long pPackageId { get; set; }

        [DataMember]
        public List<GetCheckInServiceResult> pLst { get; set; }

    }
}