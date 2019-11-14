using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetDevice_ByRowIDRp : BaseRp {

        [DataMember]
        public GetDevice_ByRowIDResult wLst { get; set; }
    }
}