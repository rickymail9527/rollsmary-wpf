using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetRoveRt : BaseRt {

        [DataMember]
        public List<GetRoveListResult> RoveLst { get; set; }

        [DataMember]
        public List<GetRoveDtlListResult> RoveDtl { get; set; }

        [DataMember]
        public List<GetRoveIdentity_ByTranNoResult> RoveIdentity { get; set; }


    }
}