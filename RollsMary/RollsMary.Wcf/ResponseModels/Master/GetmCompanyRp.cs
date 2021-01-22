using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetCompanyRp : BaseListRp {

        [DataMember]
        public List<GetCompanyResult> wLst { get; set; }
    }
}