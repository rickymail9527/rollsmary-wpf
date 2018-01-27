using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetLookUpRp : BaseListRp {

        [DataMember]
        public List<GetLookUpResult> mLst { get; set; }
    }
}