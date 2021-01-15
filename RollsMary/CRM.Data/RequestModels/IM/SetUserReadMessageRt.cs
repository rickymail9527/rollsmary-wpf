using CRM.Data.DataContext.IMChatDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class SetUserReadMessageRt : BaseListRt {
        //[DataMember]
        //public List<GetUserReadMessageResult> pLst { get; set; }
        [DataMember]
        public List<ofUserReadMessage> pLst { get; set; }
    }
}
