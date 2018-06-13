using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetInterestRate_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetInterestRate_ByRowIDResult wLst { get; set; }
    }
}