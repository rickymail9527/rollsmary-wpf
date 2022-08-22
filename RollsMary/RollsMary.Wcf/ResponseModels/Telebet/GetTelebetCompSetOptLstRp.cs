using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;

namespace RollsMary.Wcf.ResponseModels.Telebet {

    [DataContract]
    public class GetTelebetCompSetOptLstRp : BaseListRp {

        [DataMember]
        public List<GetTelebetCompSetOptLstResult> wLst { get; set; }
    }
}
