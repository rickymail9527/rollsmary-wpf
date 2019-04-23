using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetCustomQueryFilterLst_ShareRp : BaseListRp {
        [DataMember]
        public List<GetCustomQueryFilterLstResult> wLst { get; set; }
    }
}