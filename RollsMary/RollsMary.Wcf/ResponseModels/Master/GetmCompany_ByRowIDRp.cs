using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetCompany_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCompany_ByRowIDResult wLst { get; set; }
    }
}