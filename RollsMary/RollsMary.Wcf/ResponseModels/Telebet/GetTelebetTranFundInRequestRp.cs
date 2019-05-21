using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetTranFundInRequestRp : BaseListRp {
        [DataMember]
        public List<GetTelebetTranFundInRequestResult> wLst { get; set; }
    }
}