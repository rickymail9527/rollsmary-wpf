using CRM.Data.DataContext.IMChatDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.IM {
    [DataContract]
    public class GetUserReadMessageRp : BaseListRp {
        [DataMember]
        public List<ofUserReadMessage> wLst { get; set; }
    }
}