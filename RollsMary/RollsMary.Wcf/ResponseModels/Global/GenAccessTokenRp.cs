using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {

    [DataContract]
    public class GenAccessTokenRp : BaseRp {

        [DataMember]
        public string bToken { get; set; }
    }
}