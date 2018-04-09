using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAirTicketPassengerLstRt : BaseListRt {
        [DataMember]
        public DateTime? pFromDebitDt { get; set; }

        [DataMember]
        public DateTime? pToDebitDt { get; set; }

        [DataMember]
        public DateTime? pDebitDt { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public int? pSeqNo { get; set; }

        [DataMember]
        public string pFlightType { get; set; }

        [DataMember]
        public string pEName { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pEnglishPinyin { get; set; }

        [DataMember]
        public string pIDType { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public long? pDepartureAirportRid { get; set; }

        [DataMember]
        public DateTime? pTakeOffDt { get; set; }

        [DataMember]
        public long? pArrivalnDepartAirportRid { get; set; }

        [DataMember]
        public DateTime? pArrivalnTakeOffDt { get; set; }

        [DataMember]
        public long? pArrivalAirportRid { get; set; }

        [DataMember]
        public DateTime? pArrivalDt { get; set; }

        [DataMember]
        public string pDepartFlightNo { get; set; }

        [DataMember]
        public string pClassCd { get; set; }

        [DataMember]
        public char? pIsCompAcc { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public long? pBookingRid { get; set; }
        [DataMember]
        public string pFromDebitDate { get; set; }

        [DataMember]
        public string pToDebitDate { get; set; }

        [DataMember]
        public string pDebitDate { get; set; }

        [DataMember]
        public string pTakeOffDate { get; set; }

        [DataMember]
        public string pArrivalnTakeOffDate { get; set; }

        [DataMember]
        public string pArrivalDate { get; set; }
    }
}