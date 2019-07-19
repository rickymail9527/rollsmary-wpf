using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetTelebCustListRt : BaseListRt {

        [DataMember]
        public string pCustId { get; set; }

        [DataMember]
        public string pCustCName { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public DateTime? pLastUpdateFm { get; set; }

        [DataMember]
        public DateTime? pLastUpdateTo { get; set; }

        [DataMember]
        public string pPlatform { get; set; }
    }
}