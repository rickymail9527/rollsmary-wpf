using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetCheckIVRRp : BaseListRp {

        [DataMember]
        public List<GetCheckIVRResult> wLst { get; set; }
    }
}