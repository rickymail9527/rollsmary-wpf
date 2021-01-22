using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetCustomerIDAmountInfoRp : BaseListRp {
        [DataMember]
        public List<GetTelebetCustomerIDAmountInfoResult> wLst { get; set; }
    }
}