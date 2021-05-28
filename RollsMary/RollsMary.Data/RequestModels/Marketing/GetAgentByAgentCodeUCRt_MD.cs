using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetAgentByAgentCodeUCRt_MD : BaseRt {
        private string __pLineGrp;
        private string __pAgentCode;
        private string __pAgentCodeIn;
        private System.Nullable<int> __pCompNo;
        private System.Nullable<long> __pUserRid;
        private string __pIncludeTerminate;
        private string __pLocation;
        private string __pAgentType;

        [DataMember]
        public string pLineGrp { get { return __pLineGrp ?? ""; } set { __pLineGrp = value; } }

        [DataMember]
        public string pAgentCode { get { return __pAgentCode ?? ""; } set { __pAgentCode = value; } }

        [DataMember]
        public string pAgentCodeIn { get { return __pAgentCodeIn ?? ""; } set { __pAgentCodeIn = value; } }

        [DataMember]
        public System.Nullable<int> pCompNo { get { return __pCompNo ?? 0; } set { __pCompNo = value; } }

        [DataMember]
        public System.Nullable<long> pUserRid { get { return __pUserRid ?? 0; } set { __pUserRid = value; } }

        [DataMember]
        public string pIncludeTerminate { get { return __pIncludeTerminate ?? ""; } set { __pIncludeTerminate = value; } }

        [DataMember]
        public string pLocation { get { return __pLocation ?? ""; } set { __pLocation = value; } }

        [DataMember]
        public string pAgentType { get { return __pAgentType ?? ""; } set { __pAgentType = value; } }
    }
}