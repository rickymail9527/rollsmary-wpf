using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.RollingContext;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetRollTranTBListRp : BaseListRp {

        [DataMember]
        public List<GetCustomerTelbRollingResult> wLst { get; set; }
    }
}