using RollsMary.Data.DataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class SetAccountingIncomeRt : BaseRt {
        [DataMember]
        public List<GetAccountingIncomeResult> pLst { get; set; }
    }
}
