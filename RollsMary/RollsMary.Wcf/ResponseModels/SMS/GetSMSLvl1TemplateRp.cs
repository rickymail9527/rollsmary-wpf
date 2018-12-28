using RollsMary.Data.DataContext.SMSContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class GetSMSLvl1TemplateRp : BaseSMSListRp {

        [DataMember]
        public List<GetSMSLvl1TemplateResult> wLst { get; set; }


    }
}