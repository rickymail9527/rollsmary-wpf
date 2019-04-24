using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SetAgentAssistanceRt : BaseRt {

        [DataMember]
        public List<GetAgentAssistanceResult> pData { get; set; }
    }
}