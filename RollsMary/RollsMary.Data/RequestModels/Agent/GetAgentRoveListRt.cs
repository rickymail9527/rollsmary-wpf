using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentRoveListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public DateTime? pBeginCreateDate { get; set; }

        [DataMember]
        public DateTime? pEndCreateDate { get; set; }

        [DataMember]
        public DateTime? pBeginBirthDate { get; set; }

        [DataMember]
        public DateTime? pEndBirthDate { get; set; }
    }
}
