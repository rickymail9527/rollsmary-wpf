using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetAgentRt : BaseRt {

        [DataMember]
        public List<GetAgent_ByKeyResult> pAgentLstData { get; set; }

        [DataMember]
        public List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData { get; set; }

        [DataMember]
        public List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData { get; set; }

        [DataMember]
        public List<GetAgentAccountTypeTranV2LstResult> pAgentAccountTypeLogData { get; set; }

        [DataMember]
        public List<GetTranLogDetailResult> pTranLogDetail { get; set; }

    }
}