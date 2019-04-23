using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAssessV2Rp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAssessV2Result> wLst { get; set; }
    }
}