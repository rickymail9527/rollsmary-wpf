using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetEAgentMDCompInfoRt : BaseListRt {
        [DataMember]
        public long pRefRID { get; set; }

        [DataMember]
        public long pRowID { get; set; }

    }
}
