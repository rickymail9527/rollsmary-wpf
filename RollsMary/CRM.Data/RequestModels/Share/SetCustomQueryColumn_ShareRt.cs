using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class SetCustomQueryColumn_ShareRt : BaseListRt {
        [DataMember]
        public List<GetCustomQueryColumnResult> pLst { get; set; }
    }
}
