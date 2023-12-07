using RollsMary.Data.DataContext.RollingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetActionRemoteRollingRp : BaseRp {
        [DataMember]
        public GetActionRemoteRollingResult m_result { get; set; }
    }
}