using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetUnqualifiedLstRp : BaseListRp {
        [DataMember]
        public List<GetUnqualifiedLstResult> wLst { get; set; }
    }
}