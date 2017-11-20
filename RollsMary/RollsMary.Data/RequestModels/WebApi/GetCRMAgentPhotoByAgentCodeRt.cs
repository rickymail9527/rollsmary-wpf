using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMAgentPhotoByAgentCodeRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }
    }
}