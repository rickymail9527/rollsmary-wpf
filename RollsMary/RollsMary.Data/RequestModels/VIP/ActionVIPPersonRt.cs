using RollsMary.Data.DataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class ActionVIPPersonRt : BaseRt {
        [DataMember]
        public List<GetVIPPersonResult> pVIPPersonLst { get; set; }

        [DataMember]
        public List<GetVIPPersonAgentResult> pVIPPersonAgentLst { get; set; }
    }
}
