using RollsMary.Data.DataContext.CoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetAgentByCodeInRp : BaseRp {

        [DataMember]
        public GetAgentByCodeInResult data { get; set; }
    }
}