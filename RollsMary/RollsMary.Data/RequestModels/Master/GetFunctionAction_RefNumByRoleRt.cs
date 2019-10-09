using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetFunctionAction_RefNumByRoleRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pFunctionCd { get; set; }

        [DataMember]
        public long? pExcludeRoleRid { get; set; }
    }
}