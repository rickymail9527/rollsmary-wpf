using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SetAgentCard_BNURt : BaseRt {

        [DataMember]
        public List<GetAgentCard_ByCardCodeInResult> wLst { get; set; }
    }
}