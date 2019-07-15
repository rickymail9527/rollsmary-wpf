using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetMDAgentTripList_Month_MDDRp : BaseListRp {

        [DataMember]
        public List<GetMDAgentTripList_Month_MDDResult> wLst { get; set; }
    }
}