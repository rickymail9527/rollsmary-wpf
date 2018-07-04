using IM.WebAPI.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class SetChatFilesRt : BaseRt {
        [DataMember]
        public List<eFile> pLst { get; set; }
    }
}
