using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetSMSTemplateByPrefix_ShareRp : BaseListRp {

        [DataMember]
        public List<GetSMSTemplateByPrefixResult> wLst { get; set; }
    }
}