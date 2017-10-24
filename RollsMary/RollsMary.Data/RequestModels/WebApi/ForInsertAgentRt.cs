using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class ForInsertAgentRt : BaseRt {

        [DataMember]
        public GetAgent_ForCaliApiResult pAgentData { get; set; }
    }
}