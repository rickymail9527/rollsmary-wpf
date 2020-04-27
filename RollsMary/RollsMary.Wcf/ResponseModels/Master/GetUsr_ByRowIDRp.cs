using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetUsr_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetUsr_ByRowIDResult wLst { get; set; }
    }
}