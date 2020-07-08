using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    public class SetQRCodeInfoRp : BaseListRp {

        [DataMember]
        public List<SetQRCodeInfoResult> wLst { get; set; }
    }
}