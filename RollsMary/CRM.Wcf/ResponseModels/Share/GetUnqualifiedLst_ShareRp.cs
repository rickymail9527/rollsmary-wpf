using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetUnqualifiedLst_ShareRp : BaseListRp {
        [DataMember]
        public List<GetUnqualifiedLst_ShareResult> wLst { get; set; }
    }
}