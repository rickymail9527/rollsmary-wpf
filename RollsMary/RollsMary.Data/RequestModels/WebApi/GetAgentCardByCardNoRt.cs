using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgentCardByCardNoRt : BaseListRt {

        [DataMember]
        public string pCardNo { get; set; }
    }
}