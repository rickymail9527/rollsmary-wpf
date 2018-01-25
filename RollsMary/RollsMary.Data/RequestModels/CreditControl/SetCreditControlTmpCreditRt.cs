using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class SetCreditControlTmpCreditRt : BaseRt {

        [DataMember]
        public List<GetCreditControlTmpCredit_ByRowIDResult> pLst { get; set; }
    }
}