using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetIOURejectLogRt : BaseRt {

        [DataMember]
        public List<GetIOURejectLogResult> pIOURejectLogListData { get; set; }
    }
}