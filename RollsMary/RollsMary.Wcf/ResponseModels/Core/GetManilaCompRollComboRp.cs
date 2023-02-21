using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetManilaCompRollComboRp : BaseListRp {

        [DataMember]
        public List<GetManilaCompRollComboResult> wLst { get; set; }
    }
}