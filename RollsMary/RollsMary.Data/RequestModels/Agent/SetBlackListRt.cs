using RollsMary.Data.DataContext.SUNERP.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetBlackListRt : BaseRt {

        [DataMember]
        public List<GetBlackList_ByRowIDResult> pBlackListData { get; set; }
    }
}