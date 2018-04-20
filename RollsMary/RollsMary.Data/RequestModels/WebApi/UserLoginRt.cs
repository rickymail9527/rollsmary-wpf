using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class UserLoginRt : BaseRt {

        [DataMember]
        public string pUser { get; set; }

        //[DataMember]
        //public string wSalt { get; set; }

        //[DataMember]
        //public int? wIsAutologin { get; set; }

        [DataMember]
        public string pPassword { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pDomain { get; set; }

        [DataMember]
        public string pDomainGuid { get; set; }
    }
}