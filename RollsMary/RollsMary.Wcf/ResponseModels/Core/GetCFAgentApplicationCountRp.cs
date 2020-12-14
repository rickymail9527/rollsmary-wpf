using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetCFAgentApplicationCountRp : BaseRp {

        [DataMember]
        public GetCFAgentApplicationCountResult Result { get; set; }
    }
}