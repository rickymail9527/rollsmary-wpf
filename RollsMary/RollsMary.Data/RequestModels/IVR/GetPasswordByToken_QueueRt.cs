using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class GetPasswordByToken_QueueRt {

        [DataMember]
        public string bToken { get; set; }
    }
}