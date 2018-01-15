using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementDtl_ImportRt : BaseListRt {

        [DataMember]
        public List<AgentFollowImportModel> pLst { get; set; }
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }


    }
}
