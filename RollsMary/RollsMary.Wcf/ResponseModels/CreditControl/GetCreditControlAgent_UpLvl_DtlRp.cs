using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAgent_UpLvl_DtlRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlAgent_UpLvl_DtlResult> wLst { get; set; }
    }
}