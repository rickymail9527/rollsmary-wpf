using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;

namespace RollsMary.Wcf.ResponseModels.Telebet {

    [DataContract]
    public class GetTelebetCompanySiteListRp : BaseListRp {

        [DataMember]
        public List<GetTelebetCompanySiteListResult> wLst { get; set; }
    }
}
