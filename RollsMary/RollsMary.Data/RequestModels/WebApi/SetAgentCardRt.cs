using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SetAgentCardRt : BaseRt {

        [DataMember]
        public List<GetAgentCard_V2Result> wLst { get; set; }
    }
}