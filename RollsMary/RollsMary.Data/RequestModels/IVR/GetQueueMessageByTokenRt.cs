using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class GetQueueMessageByTokenRt {

        [DataMember]
        public string bToken { get; set; }
    }
}