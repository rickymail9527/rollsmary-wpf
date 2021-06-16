using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlCapitalRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlCapitalResult> wLst { get; set; }
    }
}