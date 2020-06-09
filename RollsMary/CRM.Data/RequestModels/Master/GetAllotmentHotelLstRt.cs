using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetAllotmentHotelLstRt : BaseListRt {

        [DataMember]
        public long? pHotelRID { get; set; }

        [DataMember]
        public long? pRoomRID { get; set; }

        [DataMember]
        public long? pAllotmentGroupRID { get; set; }

        [DataMember]
        public char? pIsSpecialDate { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pCounterRidXML { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}