using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetQuickTranRequestWithLoginUsrRp : BaseListRp {

        [DataMember]
        public List<SetQuickTranRequestResult> wLst { get; set; }

    }
}