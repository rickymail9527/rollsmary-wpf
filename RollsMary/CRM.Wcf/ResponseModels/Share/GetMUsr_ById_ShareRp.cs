using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetMUsr_ById_ShareRp : BaseListRp {
        [DataMember]
        public List<GetMUsr_ById_ShareResult> wLst { get; set; }
    }
}