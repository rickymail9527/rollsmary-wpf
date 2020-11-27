using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetUsrSMSTel_CountTelRt : BaseListRt {

        [DataMember]
        public List<AgentListRt> pTranAgentList { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }
    }


    public class AgentListRt {
        public string wAgentCodeIn { get; set; }
    }
}