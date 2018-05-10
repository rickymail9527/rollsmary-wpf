using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class SetCustomQuery_ShareRt : BaseListRt {
        [DataMember]
        public List<GetMUsr_ById_ShareResult> pLst { get; set; }
    }
}
