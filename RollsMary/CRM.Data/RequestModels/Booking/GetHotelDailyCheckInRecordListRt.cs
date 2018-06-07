using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelDailyCheckInRecordListRt : BaseListRt {
        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public long? pRoomRid { get; set; }

        [DataMember]
        public long? pAllotmentGroupRid { get; set; }

        [DataMember]
        public DateTime? pRoomStartDate { get; set; }

        [DataMember]
        public DateTime? pRoomEndDate { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pDebitCounterRegionXML { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public string pHotelRegion { get; set; }

        [DataMember]
        public char? pAgencyRoom { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public string pRoomStartDt { get; set; }
        [DataMember]
        public string pRoomEndDt { get; set; }
    }

}
