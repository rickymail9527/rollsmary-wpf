using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetEasyBetGameRollingHistBySessionIDRt : BaseListRt {
        [DataMember]
        public long pSessionID { get; set; }
    }
}
