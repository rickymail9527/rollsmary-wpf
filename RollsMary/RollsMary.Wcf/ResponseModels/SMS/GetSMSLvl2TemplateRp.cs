using RollsMary.Data.DataContext.SMSContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class GetSMSLvl2TemplateRp : BaseSMSListRp {

        [DataMember]
        public List<GetSMSLvl2TemplateResult> wLst { get; set; }
    }
}