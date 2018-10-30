using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetAllotmentHotelRt : BaseListRt {

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public long? pRoomRid { get; set; }

        [DataMember]
        public long? pAllotmentGroupRid { get; set; }

        [DataMember]
        public char? pIsSpecialDate { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pCounterRidXML { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }
}