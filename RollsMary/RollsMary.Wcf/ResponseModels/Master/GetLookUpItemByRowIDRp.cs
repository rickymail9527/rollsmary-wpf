using RollsMary.Data.DataContext.MasterContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetLookUpItemByRowIDRp : BaseListRp {

        [DataMember]
        public GetLookUpItemByRowIDResult wData { get; set; }
    }
}