using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelBookingRequestDtlRt : BaseListRt {
        [DataMember]
        public DateTime? pCrtDt { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pReqCounterRidXML { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public string pRegion { get; set; }

        [DataMember]
        public char? pIsRejected { get; set; }

        [DataMember]
        public string pHotelRequest { get; set; }

        [DataMember]
        public long? pHotelRequestRid { get; set; }

        [DataMember]
        public Int32? pNumberOfRoom { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pFromStartDate { get; set; }

        [DataMember]
        public DateTime? pToStartDate { get; set; }

        [DataMember]
        public long? pCounterRid { get; set; }

        [DataMember]
        public char? pIsAgentHotel { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pStatus { get; set; }
        [DataMember]
        public string pTaskType { get; set; }
        [DataMember]
        public string pCrtDate { get; set; }
        [DataMember]
        public string pStartDt { get; set; }
        [DataMember]
        public string pFromStartDt { get; set; }
        [DataMember]
        public string pToStartDt { get; set; }
    }
}