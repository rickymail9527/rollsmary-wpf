using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetAgentRt_Base : BaseRt {

        [DataMember]
        public List<GetAgent_ByKeyResult> pAgentData { get; set; }
    }
}