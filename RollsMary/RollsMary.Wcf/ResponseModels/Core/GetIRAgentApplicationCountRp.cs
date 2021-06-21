using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetIRAgentApplicationCountRp : BaseRp {

        [DataMember]
        public GetIRAgentApplicationCountResult Result { get; set; }
    }
}
