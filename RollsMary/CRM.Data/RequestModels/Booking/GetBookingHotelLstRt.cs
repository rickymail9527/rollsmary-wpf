using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingHotelLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pRegion { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFromStartDate { get; set; }

        [DataMember]
        public DateTime? pToStartDate { get; set; }

        [DataMember]
        public DateTime? pFromEndDate { get; set; }

        [DataMember]
        public DateTime? pToEndDate { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }
        [DataMember]
        public string pFromStartDt { get; set; }
        [DataMember]
        public string pToStartDt { get; set; }
        [DataMember]
        public string pFromEndDt { get; set; }
        [DataMember]
        public string pToEndDt { get; set; }

    }
}
