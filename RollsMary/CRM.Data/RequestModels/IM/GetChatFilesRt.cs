using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class GetChatFilesRt : BaseRt {
        [DataMember]
        public Guid[] pFileIDs { get; set; }
    }
}
