using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetCustomQueryColumnLst_ShareRp : BaseRp {
        [DataMember]
        public List<GetCustomQueryColumnLstResult> wLst { get; set; }
    }
}