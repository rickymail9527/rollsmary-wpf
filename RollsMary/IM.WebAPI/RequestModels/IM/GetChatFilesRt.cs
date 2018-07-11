
using System;
using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetChatFilesRt : BaseRt {
        [DataMember]
        public Guid[] pFileIDs { get; set; }
    }
}
