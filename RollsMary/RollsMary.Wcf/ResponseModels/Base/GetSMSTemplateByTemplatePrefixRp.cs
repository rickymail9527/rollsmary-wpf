using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSMSTemplateByTemplatePrefixRp : BaseListRp {

        [DataMember]
        public List<GetSMSTemplateByTemplatePrefixResult> wLst { get; set; }
    }
}