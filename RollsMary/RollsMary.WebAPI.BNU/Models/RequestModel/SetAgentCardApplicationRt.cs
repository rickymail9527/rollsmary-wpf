using RollsMary.Share.Models;
using RollsMary.WebAPI.BNU.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.BNU.Models.RequestModel
{

    [DataContract]
    public class SetAgentCardApplicationRt : BaseRt
    {

        [DataMember]
        public List<GetAgentCardApplication_ByRowIDResult> pAgentCardApplicationData { get; set; }

        [DataMember]
        public bool pSetCredit { get; set; }
    }
}