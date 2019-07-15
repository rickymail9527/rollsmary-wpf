using System;
using System.Runtime.Serialization;
namespace RollsMary.Share.Models {
    [DataContract]
    public class SetIVRActionVerifyRequestModel {
        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public DateTime wCurDateTime { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wTelExt_In { get; set; }

        [DataMember]
        public string wGuid { get; set; }

        [DataMember]
        public string wLang { get; set; }

        [DataMember]
        public string wIsTeleBet { get; set; }

        [DataMember]
        public string wStatus { get; set; }

        [DataMember]
        public long wUpdBy { get; set; }

        [DataMember]
        public DateTime wUpdDt { get; set; }

        [DataMember]
        public string RecordState { get; set; }
    }
}
