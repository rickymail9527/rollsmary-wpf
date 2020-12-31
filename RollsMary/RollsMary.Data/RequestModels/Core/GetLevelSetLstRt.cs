using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetLevelSetLstRt : BaseListRt {

        [DataMember]
        public int? wAgentLevel { get; set; }
    }
}