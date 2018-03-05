using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetHotelRoomPricingRt : BaseListRt {
        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public long? pHotelRoomRid { get; set; }

        [DataMember]
        public char? pIsSpecialDate { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public char? pwStatus { get; set; }

        [DataMember]
        public DateTime? pCrtDt { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }
}