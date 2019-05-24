using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetTransferAllTran_PrintRp : BaseListRp {
        [DataMember]
        public List<GetTransferAllTran_PrintResult> wLst { get; set; }
    }
}