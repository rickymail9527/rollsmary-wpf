using RollsMary.Data.DataContext.EMIDataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.EMI {

    [DataContract]
    public class GetUsrDepositWithdrawRequest_ByRowIDRp : BaseRp {

        [DataMember]
        public GetUsrDepositWithdrawRequest_ByRowIDResult wLst { get; set; }
    }
}