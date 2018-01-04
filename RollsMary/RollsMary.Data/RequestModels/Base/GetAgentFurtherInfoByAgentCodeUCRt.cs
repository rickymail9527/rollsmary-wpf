using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentFurtherInfoByAgentCodeUCRt : BaseRt {
        private string __pAgentCodeIn;
        private System.Nullable<int> __pCompNo;
        private System.Nullable<long> __pUserRid;
        private string __pIncludeTerminate;

        [DataMember]
        public string pAgentCodeIn { get { return __pAgentCodeIn ?? ""; } set { __pAgentCodeIn = value; } }

        [DataMember]
        public System.Nullable<int> pCompNo { get { return __pCompNo ?? 0; } set { __pCompNo = value; } }

        [DataMember]
        public System.Nullable<long> pUserRid { get { return __pUserRid ?? 0; } set { __pUserRid = value; } }

        [DataMember]
        public string pIncludeTerminate { get { return __pIncludeTerminate ?? ""; } set { __pIncludeTerminate = value; } }

    }
}