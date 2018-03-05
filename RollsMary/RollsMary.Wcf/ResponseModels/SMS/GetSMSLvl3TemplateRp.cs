using RollsMary.Data.DataContext.SMSContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class GetSMSLvl3TemplateRp : BaseSMSListRp {

        [DataMember]
        public List<GetSMSLvl3TemplateResult> wLst { get; set; }
    }
}