using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgentBySmartCardRt : BaseListRt {

        [DataMember]
        public string pCardNo { get; set; }
    }
}