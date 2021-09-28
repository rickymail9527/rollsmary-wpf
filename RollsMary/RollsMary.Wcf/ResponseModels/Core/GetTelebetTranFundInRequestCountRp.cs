using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetTelebetTranFundInRequestCountRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranFundInRequestCountResult> wLst { get; set; }
    }
}