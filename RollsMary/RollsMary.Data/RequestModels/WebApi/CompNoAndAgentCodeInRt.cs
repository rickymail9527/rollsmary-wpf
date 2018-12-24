using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class CompNoAndAgentCodeInRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}