using CRM.Data.DataContext.IMChatDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.IM {
    [DataContract]
    public class GetChatFilesRp : BaseListRp {
        [DataMember]
        public List<eFile> wLst { get; set; }
    }
}