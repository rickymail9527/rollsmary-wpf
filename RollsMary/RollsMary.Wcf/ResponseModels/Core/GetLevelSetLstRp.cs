using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetLevelSetLstRp : BaseListRp {

        [DataMember]
        public List<GetLevelSetResult> mLst { get; set; }
    }
}