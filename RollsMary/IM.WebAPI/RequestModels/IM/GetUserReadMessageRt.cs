
using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetUserReadMessageRt : BaseRt {
        [DataMember]
        public long pUserRid { get; set; }

        [DataMember]
        public long pRequestRid { get; set; }

    }
}
