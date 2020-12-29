using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSMSAgentCreditLabelRp : BaseListRp {

        [DataMember]
        public List<GetSMSAgentCreditLabelResult> wLst { get; set; }
    }
}