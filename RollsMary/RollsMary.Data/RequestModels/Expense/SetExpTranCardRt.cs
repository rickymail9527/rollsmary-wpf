using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class SetExpTranCardRt : BaseRt {

        [DataMember]
        public List<GetExpTranCard_ByRowIDResult> pExpTranData { get; set; }
    }
}