using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.WebAPI.BNU.DataContext;

namespace RollsMary.WebAPI.BNU.Models.RequestModel
{

    [DataContract]
    public class SetAgentCard_BNURt : BaseRt
    {

        [DataMember]
        public List<GetAgentCard_ByCardCodeInResult> wLst { get; set; }
    }
}
