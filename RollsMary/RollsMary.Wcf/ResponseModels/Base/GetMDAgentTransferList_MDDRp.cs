using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetMDAgentTransferList_MDDRp : BaseListRp {

        [DataMember]
        public List<GetMDAgentTransferList_MDDResult> wLst { get; set; }
    }
}