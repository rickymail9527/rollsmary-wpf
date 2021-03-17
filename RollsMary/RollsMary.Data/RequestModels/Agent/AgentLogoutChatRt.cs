using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]

    public class AgentLogoutChatRt {
        [DataMember]
        public string CountryDialingCd { get; set; }

        [DataMember]
        public string PhoneNo { get; set; }
    }
    public class AgentLogoutChatRp : BaseReponseModel {

    }
    public class BaseReponseModel {
        // For API error response
        [DataMember]
        public int code { get; set; }

        [DataMember]
        public string message { get; set; }
    }

}
