using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetFileServerInfoRp : BaseListRp {

        [DataMember]
        public List<GetFileServerInfoResult> fileServerInfoLst { get; set; }
    }
}