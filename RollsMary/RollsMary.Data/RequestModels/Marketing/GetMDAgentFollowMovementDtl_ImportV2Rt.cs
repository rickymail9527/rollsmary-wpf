using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementDtl_ImportV2Rt : BaseListRt {

        [DataMember]
        public List<AgentFollowImportV2Model> pLst { get; set; }
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }


    }
}
