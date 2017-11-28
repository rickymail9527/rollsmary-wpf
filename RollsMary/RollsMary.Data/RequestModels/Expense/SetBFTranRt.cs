using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class SetBFTranRt : BaseRt {

        [DataMember]
        public List<GetBFTran_ByRowIDResult> pBFTranData { get; set; }
    }
}