using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetRoveTranRt : BaseRt {

        [DataMember]
        public List<GetRoveListResult> pRoveTranData { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
    }
}