using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetSMSTemplateByPrefixRp : BaseRp {
        [DataMember]
        public List<GetSMSTemplateByPrefixResult> wLst { get; set; }
    }
}