using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetChipTranRp: BaseListRp  {

        [DataMember]
        public List<GetChipTranResult> wLst { get; set; }
    }
}