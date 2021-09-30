using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMemAgentFollowMovementDtl_ImportRt : BaseListRt {

        [DataMember]
        public List<MemAgentFollowImportModel> pLst { get; set; }
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }


    }
}

