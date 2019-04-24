using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetRole_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetRole_ByRowIDResult wLst { get; set; }
    }
}