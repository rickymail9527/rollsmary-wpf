using RollsMary.Data.DataContext.EMIDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.EMI {

    [DataContract]
    public class GetUsrDepositWithdrawRequestRp : BaseListRp {

        [DataMember]
        public List<GetUsrDepositWithdrawRequestResult> wLst { get; set; }
    }
}