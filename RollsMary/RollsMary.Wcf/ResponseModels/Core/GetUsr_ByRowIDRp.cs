using RollsMary.Data.DataContext.CoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetUsr_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetUsr_ByRowIDResult wLst { get; set; }
    }
}