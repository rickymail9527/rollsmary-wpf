using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetRollComboRp : BaseListRp {

        [DataMember]
        public List<GetRollComboResult> wLst { get; set; }
    }
}