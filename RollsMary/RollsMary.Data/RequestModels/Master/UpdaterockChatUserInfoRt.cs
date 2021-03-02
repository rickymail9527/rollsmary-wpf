using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class UpdateRocketChatUserInfoRt : BaseRt {
        [DataMember]
        public long userExternalId { get; set; }

        [DataMember]
        public string deptCode { get; set; }
    }

    public class GetRocketChatUserInfoRp : BaseReponseModel {
        [DataMember]
        public string CountryDialingCd { get; set; }

        [DataMember]
        public string PhoneNo { get; set; }

        [DataMember]
        public string UserName { get; set; }

        [DataMember]
        public string Username { get; set; }
    }

    public class BaseReponseModel {
        // For API error response
        [DataMember]
        public int code { get; set; }

        [DataMember]
        public string message { get; set; }
    }
}
