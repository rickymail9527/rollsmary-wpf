using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;

namespace RollsMary.Wcf.ResponseModels.Telebet {

    [DataContract]
    public class GetTelebetCommSetRp : BaseListRp {

        [DataMember]
        public List<GetTelebetCommSetResult> wLst { get; set; }
    }
}
