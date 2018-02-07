using System;
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class MDTravelMeetUpModel {

        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public long wTripRid { get; set; }
        [DataMember]
        public string wLineGrp { get; set; }
        [DataMember]
        public string wMDAgentType { get; set; }
        [DataMember]
        public int wCompNo { get; set; }
        [DataMember]
        public DateTime? wStartDateTime { get; set; }
        [DataMember]
        public DateTime? wEndDateTime { get; set; }
        [DataMember]
        public long? wUpdBy { get; set; }
        [DataMember]
        public DateTime? wUpdDt { get; set; }





    }
}
