using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetCustBlackListListRt : BaseListRt {

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pEName { get; set; }

        [DataMember]
        public DateTime? pBeginBirthDate { get; set; }

        [DataMember]
        public DateTime? pEndBirthDate { get; set; }

        [DataMember]
        public string pIDType { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public string pwIsDICJBlackList { get; set; }

        [DataMember]
        public string pwIsCompBlackList { get; set; }

        [DataMember]
        public string pwIsGroupBlackList { get; set; }

    }
}
