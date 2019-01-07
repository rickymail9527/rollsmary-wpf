using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class SetCreditControlPenaltyProblemRt : BaseRt {

        [DataMember]
        public List<GetCreditControlPenaltyProblem_ByRowIDResult> pLst { get; set; }
    }
}