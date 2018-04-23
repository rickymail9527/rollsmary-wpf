using RollsMary.Data.DataContext.OthersContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetRemittanceTran_ByRowIDRp : BaseRp {
        [DataMember]
        public GetRemittanceTran_ByRowIDResult wLst { get; set; }
    }
}