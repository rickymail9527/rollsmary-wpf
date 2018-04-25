using CRM.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.IM {
    [DataContract]
    public class GetMessageHistoryInChatRoomRp : BaseListRp {
        [DataMember]
        public List<ofMessageArchive> wLst { get; set; }
    }
}