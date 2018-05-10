using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetEasyBetGameHistBySessionIDRt : BaseListRt {
        [DataMember]
        public long pSessionID { get; set; }
    }
}
