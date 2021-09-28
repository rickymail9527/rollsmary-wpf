using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.EMIDataContext;

namespace RollsMary.Wcf.ResponseModels.EMI {

    [DataContract]
    public class GetUsrCapitalTranRp : BaseListRp {

        [DataMember]
        public List<GetUsrCapitalTranResult> wLst { get; set; }
    }
}