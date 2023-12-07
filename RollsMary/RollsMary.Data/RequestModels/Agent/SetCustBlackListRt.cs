using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetCustBlackListRt : BaseRt {

        [DataMember]
        public List<GetCustBlackList_ByRowIDResult> pCustBlackListData { get; set; }
    }
}