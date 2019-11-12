using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetCustomQueryColumn_ShareRp : BaseListRp {
        [DataMember]
        public List<GetCustomQueryColumnResult> wLst { get; set; }
    }
}