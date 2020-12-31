using RollsMary.Data.DataContext.OthersContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetJunket_ByRowIDRp : BaseRp {
        [DataMember]
        public GetJunket_ByRowIDResult wLst { get; set; }
    }
}