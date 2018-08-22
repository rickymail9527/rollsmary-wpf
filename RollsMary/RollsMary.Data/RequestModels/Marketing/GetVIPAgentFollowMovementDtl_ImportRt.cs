using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetVIPAgentFollowMovementDtl_ImportRt : BaseListRt {

        [DataMember]
        public List<VIPAgentFollowImportModel> pLst { get; set; }
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }


    }
}
