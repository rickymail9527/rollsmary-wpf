using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetSysTableTypeRp : BaseListRp {
        [DataMember]
        public List<GetSysTableTypeResult> wSysTableLst { get; set; }
    }
}