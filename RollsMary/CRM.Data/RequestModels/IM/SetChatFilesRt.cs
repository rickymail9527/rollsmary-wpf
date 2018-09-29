using CRM.Data.DataContext.IMChatDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class SetChatFilesRt : BaseListRt {
        [DataMember]
        public List<eFile> pLst { get; set; }
    }
}
