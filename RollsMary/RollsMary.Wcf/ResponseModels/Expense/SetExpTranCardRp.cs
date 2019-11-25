using RollsMary.Data.DataContext.ExpenseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Expense {

    [DataContract]
    public class SetExpTranCardRp : BaseRp {

        [DataMember]
        public List<SetProcessExpTranResult> wLst { get; set; }
    }
}