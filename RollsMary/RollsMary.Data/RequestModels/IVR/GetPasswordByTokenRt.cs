using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class GetPasswordByTokenRt {

        [DataMember]
        public string bToken { get; set; }
    }
}