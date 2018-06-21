
using System;
using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetChatFilesRt {
        [DataMember]
        public Guid[] pFileIDs { get; set; }
    }
}
