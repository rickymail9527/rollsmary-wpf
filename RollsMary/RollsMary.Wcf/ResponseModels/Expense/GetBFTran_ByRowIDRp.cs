using RollsMary.Data.DataContext.ExpenseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class GetBFTran_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetBFTran_ByRowIDResult wResult { get; set; }
    }
}