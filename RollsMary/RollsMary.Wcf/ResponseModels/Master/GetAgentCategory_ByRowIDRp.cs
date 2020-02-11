using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetAgentCategory_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetAgentCategory_ByRowIDResult wData { get; set; }
    }
}