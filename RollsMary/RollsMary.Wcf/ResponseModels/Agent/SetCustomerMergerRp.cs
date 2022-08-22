using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SetCustomerMergerRp : BaseRp {
        public int rtn;
    }
}