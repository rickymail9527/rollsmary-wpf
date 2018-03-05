using RollsMary.Data.DataContext.MarkerContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentByCodeInRp : BaseRp {
        [DataMember]
        public GetAgentByCodeInResult m_result { get; set; }
    }
}