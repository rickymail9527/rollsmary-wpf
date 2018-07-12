using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetCompanyGPSLstRp : BaseListRp {
        [DataMember]
        public List<GetCompanyGPSLstResult> wLst { get; set; }

    }
}