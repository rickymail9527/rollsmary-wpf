using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomRequestHotelLstRt : BaseRt {
        [DataMember]
        public string pDeptCd { get; set; }

        [DataMember]
        public string pRegionCd { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pHotelType { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
