using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetTelbCustLoginRt : BaseListRt {

        [DataMember]
        public string pTelbCustId { get; set; }

        [DataMember]
        public string pTelbPw { get; set; }

        [DataMember]
        public string pbyPassLogin { get; set; }

        [DataMember]
        public string pPlatform { get; set; }
    }
}