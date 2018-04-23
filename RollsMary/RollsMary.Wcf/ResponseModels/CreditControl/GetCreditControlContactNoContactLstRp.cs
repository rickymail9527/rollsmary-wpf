using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlContactNoContactLstRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlContactNoContactLstResult> wLst { get; set; }
    }
}