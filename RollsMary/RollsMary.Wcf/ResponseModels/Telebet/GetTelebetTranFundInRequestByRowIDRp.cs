using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranFundInRequestByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranFundInRequestByRowIDResult> wLst { get; set; }
    }
}