using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAgent_UpLvl_AgentLevelRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlAgent_UpLvl_AgentLevelResult> wLst { get; set; }
    }
}