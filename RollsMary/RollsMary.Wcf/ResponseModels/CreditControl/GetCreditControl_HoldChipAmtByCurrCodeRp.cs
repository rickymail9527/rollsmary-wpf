using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControl_HoldChipAmtByCurrCodeRp : BaseListRp {

        [DataMember]
        public List<GetCreditControl_HoldChipAmtByCurrCodeResult> wLst { get; set; }
    }
}