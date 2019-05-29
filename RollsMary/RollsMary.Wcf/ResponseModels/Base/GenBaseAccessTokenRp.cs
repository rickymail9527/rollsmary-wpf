using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GenBaseAccessTokenRp : BaseRp {
        [DataMember]
        public string bToken { get; set; }
    }
}